runner_sources = [
  shared_sources,

  'platforms/fds.vala',
  'platforms/game-boy.vala',
  'platforms/game-boy-advance.vala',
  'platforms/game-gear.vala',
  'platforms/master-system.vala',
  'platforms/neo-geo-pocket.vala',
  'platforms/nes.vala',
  'platforms/nintendo-64.vala',
  'platforms/pc-engine.vala',
  'platforms/pc-engine-cd.vala',
  'platforms/sg-1000.vala',
  'platforms/super-nes.vala',
  'platforms/virtual-boy.vala',
  'platforms/wonderswan.vala',

  'core-module.vala',
  'frame-source.vala',
  'main.vala',
  'input-handler.vala',
  'opengl-renderer.vala',
  'pa-player.vala',
  'platform-server.vala',
  'process-util.c',
  'process-util.vala',
  'renderer.vala',
  'runner.vala',
  'runner-server.vala',
  'software-renderer.vala',
]

runner_deps = [
  shared_deps,
  gio,
  gio_unix,
  gmodule,
  dependency('gl'),
  dependency('libpulse-simple'),
  dependency('sdl2'),
  valac.find_library('posix'),
]

runner_c_args = [
  '-DGETTEXT_PACKAGE="' + meson.project_name () + '"',
  '-DG_LOG_DOMAIN="Highscore-Runner"',
  '-Wno-unused-parameter',
]

runner_vala_args = [
  '-D', 'RUNNER_PROCESS',
  '--vapidir=@0@'.format(vapidir),
  '--disable-since-check',
]

executable('highscore-runner', runner_sources,
  dependencies: runner_deps,
  include_directories: confinc,
  c_args: runner_c_args,
  vala_args: runner_vala_args,
  install_dir: libexecdir,
  install: true,
)