#include <lauxlib.h>
#include <lua.h>
#include <lualib.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include <newm/newm.h>

#define MAX_DEPTH 32
#define OBJECT "newm.object"

/*
 * Loading a configuration again starts from scratch. The one before is kept as long as there are functions of it.
 */
struct state {
    lua_State* lua;
    size_t refs;
};

struct function {
    struct state* state;
    int ref;
};

static struct newm_value* to_value(lua_State* L, int index, int depth);
static void push_value(lua_State* L, const struct newm_value* value);

static struct state* get_state(lua_State* L){
    return *(struct state**)lua_getextraspace(L);
}

static void unref_state(struct state* state){
    if(--state->refs) return;
    lua_close(state->lua);
    free(state);
}

static int add_traceback(lua_State* L){
    luaL_traceback(L, L, luaL_tolstring(L, 1, NULL), 1);
    return 1;
}

/*
 * Functions of the configuration
 */
static struct newm_value* call_function(void* data, size_t argc, struct newm_value* const* argv){
    const struct function* function = data;
    lua_State* L = function->state->lua;
    int top = lua_gettop(L);
    if(!lua_checkstack(L, argc + LUA_MINSTACK)) return NULL;

    lua_pushcfunction(L, add_traceback);
    lua_rawgeti(L, LUA_REGISTRYINDEX, function->ref);
    for(size_t i=0; i<argc; i++) push_value(L, argv[i]);
    struct newm_value* result = NULL;
    if(lua_pcall(L, argc, 1, top + 1) == LUA_OK) result = to_value(L, -1, 0);
    else fprintf(stderr, "Config: %s\n", lua_tostring(L, -1));
    lua_settop(L, top);
    return result;
}

static void destroy_function(void* data){
    struct function* function = data;
    luaL_unref(function->state->lua, LUA_REGISTRYINDEX, function->ref);
    unref_state(function->state);
    free(function);
}

static int call_action(lua_State* L);

static struct newm_value* to_function(lua_State* L, int index){
    struct function* function = malloc(sizeof(struct function));
    if(!function) abort();
    lua_pushvalue(L, index);
    *function = (struct function){ .state = get_state(L), .ref = luaL_ref(L, LUA_REGISTRYINDEX) };
    function->state->refs++;
    struct newm_value* value = newm_function(call_function, destroy_function, function);

    /* Shown by newmctl binds */
    lua_Debug where;
    lua_pushvalue(L, index);
    if(lua_tocfunction(L, index) == call_action){
        lua_getupvalue(L, index, 1);
        value->function.name = strdup(lua_tostring(L, -1));
        lua_pop(L, 2);
    }else if(lua_getinfo(L, ">S", &where)){
        size_t size = strlen(where.short_src) + 16;
        value->function.name = malloc(size);
        if(value->function.name) snprintf(value->function.name, size, "%s:%d", where.short_src, where.linedefined);
    }
    return value;
}

/*
 * Tables: A list if there is nothing but 1, 2, .., otherwise by name - sorted, since Lua does not know about their order
 */
static int compare_keys(const void* a, const void* b){
    return strcmp(*(const char* const*)a, *(const char* const*)b);
}

static struct newm_value* to_table(lua_State* L, int index, int depth){
    size_t n = 0, length = lua_rawlen(L, index);
    lua_pushnil(L);
    for(; lua_next(L, index); lua_pop(L, 1)) n++;

    if(n == length){
        struct newm_value* list = newm_list();
        for(size_t i=1; i<=n; i++){
            lua_rawgeti(L, index, i);
            newm_list_add(list, to_value(L, -1, depth));
            lua_pop(L, 1);
        }
        return list;
    }

    const char** keys = malloc(n * sizeof(char*));
    if(!keys) abort();
    lua_createtable(L, 0, n); // By the text of the key
    int by_text = lua_gettop(L);
    size_t at = 0;
    lua_pushnil(L);
    for(; lua_next(L, index); lua_pop(L, 1)){
        /* Converting the key itself would confuse lua_next */
        lua_pushvalue(L, -2);
        keys[at] = lua_tostring(L, -1);
        if(!keys[at]){
            lua_pop(L, 1);
            continue;
        }
        at++;
        lua_pushvalue(L, -2);
        lua_rawset(L, by_text);
    }
    qsort(keys, at, sizeof(char*), compare_keys);

    struct newm_value* table = newm_table();
    for(size_t i=0; i<at; i++){
        lua_getfield(L, by_text, keys[i]);
        newm_table_set(table, keys[i], to_value(L, -1, depth));
        lua_pop(L, 1);
    }
    lua_settop(L, by_text - 1);
    free(keys);
    return table;
}

static struct newm_value* to_value(lua_State* L, int index, int depth){
    index = lua_absindex(L, index);
    switch(lua_type(L, index)){
    case LUA_TBOOLEAN: return newm_bool(lua_toboolean(L, index));
    case LUA_TNUMBER: return newm_number(lua_tonumber(L, index));
    case LUA_TSTRING: return newm_string(lua_tostring(L, index));
    case LUA_TFUNCTION: return to_function(L, index);
    case LUA_TTABLE:
        if(luaL_getmetafield(L, index, OBJECT) != LUA_TNIL){
            struct newm_value* id = newm_number(lua_tonumber(L, -1));
            lua_pop(L, 1);
            return id;
        }
        if(depth == MAX_DEPTH || !lua_checkstack(L, LUA_MINSTACK)){
            fprintf(stderr, "Config: Ignoring a table which contains itself\n");
            return NULL;
        }
        return to_table(L, index, depth + 1);
    default: return NULL;
    }
}

static void push_value(lua_State* L, const struct newm_value* value){
    luaL_checkstack(L, LUA_MINSTACK, NULL);
    switch(newm_type(value)){
    case NEWM_BOOL:
        lua_pushboolean(L, value->boolean);
        break;
    case NEWM_NUMBER:
        if(value->number == floor(value->number) && fabs(value->number) < 1e15) lua_pushinteger(L, value->number);
        else lua_pushnumber(L, value->number);
        break;
    case NEWM_STRING:
        lua_pushstring(L, value->string);
        break;
    case NEWM_LIST:
    case NEWM_TABLE:
        lua_newtable(L);
        for(size_t i=0; i<value->list.n; i++){
            push_value(L, value->list.items[i]);
            if(value->type == NEWM_TABLE) lua_setfield(L, -2, value->list.keys[i]);
            else lua_rawseti(L, -2, i + 1);
        }
        break;
    case NEWM_LAYOUT:
        lua_getglobal(L, "newm");
        break;
    default:
        lua_pushnil(L);
        break;
    }
}

/*
 * newm.<action>(..), see doc/actions.md of newm-next-core
 */
static int run_action(lua_State* L, const char* name, const struct newm_value* self, int first){
    size_t argc = 0, given = lua_gettop(L) - first + 1;
    struct newm_value** argv = calloc(given + 1, sizeof(struct newm_value*));
    if(!argv) abort();
    if(self) argv[argc++] = (struct newm_value*)self;
    for(size_t i=0; i<given; i++) argv[argc++] = to_value(L, first + i, 0);

    char* error = NULL;
    struct newm_value* result = newm_action(name, argc, argv, &error);
    for(size_t i=self ? 1 : 0; i<argc; i++) newm_unref(argv[i]);
    free(argv);
    if(error){
        lua_pushfstring(L, "newm.%s: %s", name, error);
        free(error);
        newm_unref(result);
        return luaL_error(L, "%s", lua_tostring(L, -1));
    }
    push_value(L, result);
    newm_unref(result);
    return 1;
}

static int call_action(lua_State* L){
    return run_action(L, lua_tostring(L, lua_upvalueindex(1)), NULL, 1);
}

static int find_action(lua_State* L){
    const char* name = luaL_checkstring(L, 2);
    if(!newm_has_action(name)) return luaL_error(L, "there is no newm.%s", name);
    lua_pushstring(L, name);
    lua_pushcclosure(L, call_action, 1);
    lua_pushvalue(L, 2);
    lua_pushvalue(L, -2);
    lua_rawset(L, 1);
    return 1;
}

/*
 * newm.backlight{..} and the like: Functions of the core knowing which one they belong to. Both object.get() and
 * object:get() are fine
 */
struct method {
    const char* name, *action;
};

static int call_method(lua_State* L){
    struct newm_value* id = newm_number(lua_tonumber(L, lua_upvalueindex(2)));
    bool with_self = lua_istable(L, 1) && luaL_getmetafield(L, 1, OBJECT) != LUA_TNIL;
    if(with_self) lua_pop(L, 1);
    const char* action = lua_tostring(L, lua_upvalueindex(1));
    int results = run_action(L, action, id, with_self ? 2 : 1);
    newm_unref(id);
    return results;
}

/* The id is at the top of the stack */
static int push_object(lua_State* L, const struct method* methods){
    int id = lua_gettop(L);
    lua_newtable(L);
    for(; methods->name; methods++){
        lua_pushstring(L, methods->action);
        lua_pushvalue(L, id);
        lua_pushcclosure(L, call_method, 2);
        lua_setfield(L, -2, methods->name);
    }
    lua_createtable(L, 0, 1);
    lua_pushvalue(L, id);
    lua_setfield(L, -2, OBJECT);
    lua_setmetatable(L, -2);
    return 1;
}

static int new_backlight(lua_State* L){
    static const struct method methods[] = { { "get", "backlight_get" }, { "set", "backlight_set" }, { "callback", "backlight_callback" }, { 0 } };
    run_action(L, "backlight_new", NULL, 1);
    return push_object(L, methods);
}

static int new_wob(lua_State* L){
    static const struct method methods[] = { { "display", "wob_display" }, { 0 } };
    run_action(L, "wob_new", NULL, 1);
    return push_object(L, methods);
}

static int load_config(lua_State* L){
    const char* path = lua_tostring(L, 1);
    luaL_openlibs(L);

    /* Modules next to it */
    const char* name = strrchr(path, '/');
    lua_getglobal(L, "package");
    if(name) lua_pushlstring(L, path, name - path);
    else lua_pushliteral(L, ".");
    lua_getfield(L, -2, "path");
    lua_pushfstring(L, "%s/?.lua;%s/?/init.lua;%s", lua_tostring(L, -2), lua_tostring(L, -2), lua_tostring(L, -1));
    lua_setfield(L, -4, "path");
    lua_settop(L, 1);

    lua_newtable(L);
    lua_pushcfunction(L, new_backlight);
    lua_setfield(L, -2, "backlight");
    lua_pushcfunction(L, new_wob);
    lua_setfield(L, -2, "wob");
    lua_createtable(L, 0, 1);
    lua_pushcfunction(L, find_action);
    lua_setfield(L, -2, "__index");
    lua_setmetatable(L, -2);
    lua_getglobal(L, "package");
    lua_getfield(L, -1, "loaded");
    lua_pushvalue(L, 2);
    lua_setfield(L, -2, "newm");
    lua_settop(L, 2);
    lua_setglobal(L, "newm");

    /* What is set by the file is the configuration, unless it returns one */
    if(luaL_loadfile(L, path) != LUA_OK) return lua_error(L);
    lua_newtable(L);
    lua_createtable(L, 0, 1);
    lua_pushglobaltable(L);
    lua_setfield(L, -2, "__index");
    lua_setmetatable(L, -2);
    lua_pushvalue(L, -1);
    lua_setupvalue(L, 2, 1);
    lua_insert(L, 2);
    lua_call(L, 0, 1);
    if(!lua_istable(L, -1)) lua_settop(L, 2);
    return 1;
}

static struct newm_value* load(const char* path, char** error){
    struct state* state = malloc(sizeof(struct state));
    if(!state) abort();
    *state = (struct state){ .lua = luaL_newstate(), .refs = 1 };
    if(!state->lua) abort();
    *(struct state**)lua_getextraspace(state->lua) = state;

    lua_State* L = state->lua;
    lua_pushcfunction(L, add_traceback);
    lua_pushcfunction(L, load_config);
    lua_pushstring(L, path);
    struct newm_value* config = NULL;
    if(lua_pcall(L, 1, 1, 1) == LUA_OK) config = to_value(L, -1, 0);
    else *error = strdup(lua_tostring(L, -1));
    lua_settop(L, 0);
    unref_state(state);
    return config;
}

int main(int argc, char** argv){
    static const struct newm_frontend frontend = {
        .name = "newm-lua",
        .extension = "lua",
        .default_config = DEFAULT_CONFIG,
        .session_command = "start-newm",
        .load = load
    };
    return newm_main(argc, argv, &frontend);
}
