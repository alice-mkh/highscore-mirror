vala_sources = [
  'game-cube-header.vala',
  'game-cube-platform.vala',
  'game-cube-plugin.vala',
  'game-cube-runner.vala',
]

c_args = [
  '-DG_LOG_DOMAIN="GamesGameCube"'
]

game_cube_resources = gnome.compile_resources (
  'game-cube',
  'game-cube.gresource.xml',
  c_name: 'resources'
)

shared_module (
  'games-' + plugin_name + '-plugin',
  vala_sources + game_cube_resources,
  dependencies: gnome_games_dep,
  c_args: c_args,
  install: true,
  install_dir: plugins_dir
)
