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

search_provider_conf = configuration_data()
search_provider_conf.set('appid', application_id)
search_provider_conf.set('path', application_path)
configure_file(
  configuration: search_provider_conf,
  input: 'org.gnome.World.Highscore2.SearchProvider.ini.in',
  install_dir: datadir / 'gnome-shell' / 'search-providers',
  install: true,
  output: '@0@.SearchProvider.ini'.format(application_id)
)

search_provider_dbus_conf = configuration_data()
search_provider_dbus_conf.set('appid', application_id)
search_provider_dbus_conf.set('libexecdir', libexecdir)
configure_file (
  input: 'org.gnome.World.Highscore2.SearchProvider.service.in',
  output: '@0@.SearchProvider.service'.format(application_id),
  configuration: search_provider_dbus_conf,
  install: true,
  install_dir: datadir / 'dbus-1' / 'services'
)