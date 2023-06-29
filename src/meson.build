highscore_sources = [
  'main.vala',
  'application.vala',
  'core-register.vala',
  'core-register-iterator.vala',
  'core-registrar.vala',
  'core-view.vala',
  'frame-source.vala',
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
]

highscore_sources += gnome.compile_resources('highscore-resources',
  'highscore.gresource.xml',
  c_name: 'highscore'
)

highscore_c_args = [
  '-DGETTEXT_PACKAGE="' + meson.project_name () + '"',
  '-DG_LOG_DOMAIN="Highscore"',
]

executable('highscore', highscore_sources,
  dependencies: highscore_deps,
  include_directories: confinc,
  c_args: highscore_c_args,
  install: true,
)