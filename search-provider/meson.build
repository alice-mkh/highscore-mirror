search_provider_c_args = [
  '-DGETTEXT_PACKAGE="' + meson.project_name () + '"',
  '-DG_LOG_DOMAIN="HighscoreSearchProvider"',
]

search_provider_sources = [
  'main.vala',
  'platform-list.vala',
  'search-provider.vala',
]

search_provider_deps = [
  config_dep,

  gio,
  gtk,
  sqlite,
]

executable ('highscore-search-provider',
  search_provider_sources,
  dependencies: search_provider_deps,
  c_args: search_provider_c_args,
  include_directories: confinc,
  install: true,
  install_dir: libexecdir
)