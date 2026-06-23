highscore_sources = [
  shared_sources,

  'application.vala',
  'core-register.vala',
  'main-window.vala',
  'platform.vala',
  'platform-register.vala',
  'runner-window.vala',
  'standalone-window.vala',
]

highscore_blueprints = [
  'main-window.blp',
  'shortcuts-dialog.blp',
  'standalone-window.blp',
]

runner_sources = [
  shared_sources,
]

search_provider_sources = [
  'platform.vala',
  'platform-register.vala',
  'search-provider.vala',
]

subdir('display')
subdir('firmware')
subdir('game')
subdir('input')
subdir('library')
subdir('overlay-controls')
subdir('platforms')
subdir('preferences')
subdir('properties')
subdir('runner')
subdir('snapshot')
subdir('utils')
subdir('video-filter')
subdir('welcome')
subdir('widgets')

highscore_deps = [
  config_dep,

  egl,
  epoxy,
  gee,
  gio,
  gio_unix,
  gmodule,
  glycin,
  glycin_gtk,
  gtk,
  json_glib,
  libadwaita,
  libhighscore,
  libmanette,
  librsvg,
  libmirage,
  libfeedback,
  libarchive,
  sqlite,
  gl,
  vulkan,
  posix_ext,
  m,
  valac.find_library('linux'),
]

runner_deps = [
  config_dep,

  egl,
  epoxy,
  gio,
  gio_unix,
  gl,
  gtk,
  gmodule,
  libhighscore,
  pulse,
  m,
  valac.find_library('posix'),
  posix_ext,
]

search_provider_deps = [
  config_dep,

  gee,
  gio,
  gtk,
  sqlite,
  libhighscore,
]

resource_conf = configuration_data()
resource_conf.set('appid', application_id)

highscore_ui = []
foreach blp : highscore_blueprints
  highscore_ui += fs.replace_suffix(fs.name(blp), '.ui')
endforeach

blueprints = custom_target('blueprints',
  input: highscore_blueprints,
  output: highscore_ui,
  command: [find_program('blueprint-compiler'), 'batch-compile', '@OUTDIR@', '@CURRENT_SOURCE_DIR@', '@INPUT@'],
)

highscore_resources = gnome.compile_resources('highscore-resources',
  configure_file(
    input: 'highscore.gresource.xml.in',
    output: 'highscore.gresource.xml',
    configuration: resource_conf
  ),
  source_dir: [meson.current_source_dir(), meson.current_build_dir()],
  c_name: 'highscore',
  dependencies: [metainfo_file, blueprints]
)

highscore_c_args = [
  '-DUI_PROCESS',
  '-DGETTEXT_PACKAGE="' + meson.project_name () + '"',
  '-DG_LOG_DOMAIN="Highscore"',
  '-DLIBFEEDBACK_USE_UNSTABLE_API',
]

highscore_vala_args = [
  '-D', 'UI_PROCESS',
  '--vapidir=@0@'.format(vapidir),
  '--disable-since-check',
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

search_provider_c_args = [
  '-DGETTEXT_PACKAGE="' + meson.project_name () + '"',
  '-DG_LOG_DOMAIN="HighscoreSearchProvider"',
  '-DSEARCH_PROVIDER',
]

highscore_lib = static_library(
  'highscore',
  highscore_sources + highscore_resources,
  dependencies: highscore_deps,
  include_directories: confinc,
  c_args: highscore_c_args,
  vala_args: highscore_vala_args,
  install: false,
)

highscore_dep = declare_dependency(
  dependencies: highscore_deps,
  include_directories: [confinc, '.'],
  link_with: highscore_lib,
)

executable('highscore',
  highscore_resources + [ 'main.vala' ],
  dependencies: highscore_dep,
  c_args: highscore_c_args,
  vala_args: highscore_vala_args,
  install: true,
)

executable('highscore-runner', runner_sources,
  dependencies: runner_deps,
  include_directories: confinc,
  c_args: runner_c_args,
  vala_args: runner_vala_args,
  install_dir: libexecdir,
  install: true,
)

executable ('highscore-search-provider',
  search_provider_sources,
  dependencies: search_provider_deps,
  c_args: search_provider_c_args,
  include_directories: confinc,
  install: true,
  install_dir: libexecdir
)
