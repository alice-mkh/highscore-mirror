runner_sources = [
  shared_sources,

  'platforms/atari-2600.vala',
  'platforms/atari-7800.vala',
  'platforms/atari-lynx.vala',
  'platforms/fds.vala',
  'platforms/game-boy.vala',
  'platforms/master-system.vala',
  'platforms/mega-drive.vala',
  'platforms/nes.vala',
  'platforms/nintendo-64.vala',
  'platforms/pc-engine.vala',
  'platforms/pc-engine-cd.vala',
  'platforms/playstation.vala',
  'platforms/sega-saturn.vala',
  'platforms/sg-1000.vala',
  'platforms/super-nes.vala',

  'core-module.vala',
  'frame-source.vala',
  'frontend-impl.vala',
  'main.vala',
  'opengl-renderer.vala',
  'pa-player.vala',
  'platform-server.vala',
  'process-utils.c',
  'process-utils.vala',
  'renderer.vala',
  'runner.vala',
  'runner-server.vala',
  'software-renderer.vala',
  'vulkan-renderer.vala',
  'vulkan-utils.c',
  'vulkan-utils.vala',
]

runner_deps = [
  shared_deps,
  gio,
  gio_unix,
  gmodule,
  dependency('libpulse-simple'),
  dependency('sdl2'),
  dependency('vulkan'),
  valac.find_library('posix'),
  valac.find_library('sdl-ext', dirs: vapidir),
]

runner_c_args = [
  '-DRUNNER_PROCESS',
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
