mime_types = [
  'application/vnd.nintendo.nitro.rom',
  'application/vnd.nintendo.snes.rom',
  'application/x-atari-2600-rom',
  'application/x-atari-7800-rom',
  'application/x-atari-lynx-rom',
  'application/x-cue',
  'application/x-fds-disk',
  'application/x-gameboy-rom',
  'application/x-gameboy-color-rom',
  'application/x-gamegear-rom',
  'application/x-genesis-rom',
  'application/x-genesis-32x-rom',
  'application/x-gba-rom',
  'application/x-mame-chd',
  'application/x-n64-rom',
  'application/x-neo-geo-pocket-rom',
  'application/x-neo-geo-pocket-color-rom',
  'application/x-nes-rom',
  'application/x-nintendo-ds-rom',
  'application/x-pc-engine-rom',
  'application/x-sms-rom',
  'application/x-sg1000-rom',
  'application/x-virtual-boy-rom',
  'application/x-wonderswan-rom',
  'application/x-wonderswan-color-rom',
]

desktop_conf = configuration_data()
desktop_conf.set('appid', application_id)
desktop_conf.set('mimetypes', ';'.join(mime_types) + ';')
desktop_file = i18n.merge_file(
  type: 'desktop',
  input: configure_file(
    input: files('app.drey.Highscore.desktop.in.in'),
    output: 'app.drey.Highscore.desktop.in',
    configuration: desktop_conf
  ),
  output: '@0@.desktop'.format(application_id),
  po_dir: '../po',
  install: true,
  install_dir: datadir / 'applications'
)

desktop_utils = find_program('desktop-file-validate', required: false)
if desktop_utils.found()
  test('Validate desktop file', desktop_utils, args: [desktop_file])
endif

metainfo_conf = configuration_data()
metainfo_conf.set('appid', application_id)
metainfo_file = i18n.merge_file(
  input: configure_file(
    input: files('app.drey.Highscore.metainfo.xml.in.in'),
    output: 'app.drey.Highscore.metainfo.xml.in',
    configuration: metainfo_conf
  ),
  output: '@0@.metainfo.xml'.format(application_id),
  po_dir: '../po',
  install: true,
  install_dir: datadir / 'metainfo'
)

appstreamcli = find_program('appstreamcli', required: false)
if appstreamcli.found()
  test('Validate appstream file', appstreamcli,
    args: ['validate', '--no-net', '--explain', metainfo_file]
  )
endif

service_conf = configuration_data()
service_conf.set('appid', application_id)
service_conf.set('bindir', bindir)
configure_file(
  input: 'app.drey.Highscore.service.in',
  output: '@0@.service'.format(application_id),
  configuration: service_conf,
  install_dir: datadir / 'dbus-1' / 'services'
)

search_provider_conf = configuration_data()
search_provider_conf.set('appid', application_id)
search_provider_conf.set('path', application_path)
configure_file(
  configuration: search_provider_conf,
  input: 'app.drey.Highscore.SearchProvider.ini.in',
  install_dir: datadir / 'gnome-shell' / 'search-providers',
  install: true,
  output: '@0@.SearchProvider.ini'.format(application_id)
)

search_provider_dbus_conf = configuration_data()
search_provider_dbus_conf.set('appid', application_id)
search_provider_dbus_conf.set('libexecdir', libexecdir)
configure_file (
  input: 'app.drey.Highscore.SearchProvider.service.in',
  output: '@0@.SearchProvider.service'.format(application_id),
  configuration: search_provider_dbus_conf,
  install: true,
  install_dir: datadir / 'dbus-1' / 'services'
)

install_subdir('controls',
  install_dir: datadir / 'highscore'
)

install_subdir('controllers',
  install_dir: datadir / 'highscore'
)

install_subdir('filters',
  install_dir: datadir / 'highscore'
)

install_subdir('gamepads',
  install_dir: datadir / 'highscore'
)

install_subdir('overlays',
  install_dir: datadir / 'highscore'
)

subdir('databases')
subdir('icons')
subdir('schemas')
