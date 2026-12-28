project(
	'newm-next-lua',
	'c',
	version: '0.5.0',
	license: 'MIT',
	meson_version: '>=1.3',
	default_options: ['c_std=gnu11', 'warning_level=2', 'buildtype=release'],
)

newm = dependency('newm')
lua = dependency('lua', 'lua5.4', 'lua5.5', version: '>=5.4')

config_dir = get_option('datadir') / 'newm-lua'
install_data('config/config.lua', install_dir: config_dir)
install_data('types/newm.lua', install_dir: config_dir / 'types')

newm_lua = executable(
	'start-newm',
	'src/main.c',
	dependencies: [newm, lua],
	c_args: [
		'-Wno-unused-parameter',
		'-DDEFAULT_CONFIG="@0@"'.format(get_option('prefix') / config_dir / 'config.lua'),
	],
	install: true,
	install_rpath: get_option('prefix') == '/usr' ? '' : get_option('prefix') / get_option('libdir'),
)

install_data('newm-lua.desktop', install_dir: get_option('datadir') / 'wayland-sessions')

test('config', find_program('tests/run.sh'), args: [newm_lua, files('config/config.lua', 'tests/config.lua')])
