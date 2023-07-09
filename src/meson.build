highscore_sources = [
  'main.vala',
  'application.vala',
  'core.vala',
  'core-register.vala',
  'core-register-iterator.vala',
  'core-registrar.vala',
  'core-view.vala',
  'filename.vala',
  'fingerprint.vala',
  'frame-source.vala',
  'pa-player.vala',
  'window.vala',
]

highscore_deps = [
  config_dep,

  cc.find_library('m', required : false),
  gio,
  gmodule,
  gtk,
  libadwaita,
  libhighscore,
  libmanette,
  dependency('libpulse-simple'),
  dependency('samplerate'),
]

highscore_sources += gnome.compile_resources('highscore-resources',
  'highscore.gresource.xml',
  c_name: 'highscore'
)

highscore_c_args = [
  '-DGETTEXT_PACKAGE="' + meson.project_name () + '"',
  '-DG_LOG_DOMAIN="Highscore"',
]

highscore_vala_args = [
  '--vapidir=@0@'.format(vapidir),
  '--disable-since-check',
]

executable('highscore', highscore_sources,
  dependencies: highscore_deps,
  include_directories: confinc,
  c_args: highscore_c_args,
  vala_args: highscore_vala_args,
  install: true,
)