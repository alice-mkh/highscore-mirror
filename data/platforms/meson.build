platform_settings = [
  'game-boy',
  'game-boy-advance',
  'master-system',
  'nintendo-64',
  'nintendo-ds',
  'pc-engine',
  'virtual-boy',
  'wonderswan',
]

foreach platform : platform_settings
  install_data(platform + '.gschema.xml',
    rename: 'app.drey.Highscore.' + platform + '.gschema.xml',
    install_dir: datadir / 'glib-2.0'/ 'schemas'
  )
endforeach

if compile_schemas.found()
  test('Validate platform schema files',
    compile_schemas,
    args: ['--strict', '--dry-run', meson.current_source_dir()]
  )
endif
