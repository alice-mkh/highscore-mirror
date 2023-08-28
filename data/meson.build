desktop_conf = configuration_data()
desktop_conf.set('appid', application_id)
desktop_file = i18n.merge_file(
  type: 'desktop',
  input: configure_file(
    input: files('org.gnome.World.Highscore2.desktop.in.in'),
    output: 'org.gnome.World.Highscore2.desktop.in',
    configuration: desktop_conf
  ),
  output: '@0@.desktop'.format(application_id),
  type: 'desktop',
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
    input: files('org.gnome.World.Highscore2.metainfo.xml.in.in'),
    output: 'org.gnome.World.Highscore2.metainfo.xml.in',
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

install_data('org.gnome.World.Highscore2.gschema.xml',
  install_dir: datadir / 'glib-2.0'/ 'schemas'
)

compile_schemas = find_program('glib-compile-schemas', required: false)
if compile_schemas.found()
  test('Validate schema file',
       compile_schemas,
       args: ['--strict', '--dry-run', meson.current_source_dir()])
endif

subdir('icons')
