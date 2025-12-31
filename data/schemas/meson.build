schemas = [
  'game',
  'gamepad',
  'platform',
  'state',
  'video-filter',
]

platform_schemas = [
  'game-boy',
  'game-boy-advance',
  'master-system',
  'nintendo-64',
  'nintendo-ds',
  'pc-engine',
  'playstation',
  'sega-saturn',
  'virtual-boy',
  'wonderswan',
]

install_data('app.drey.Highscore.gschema.xml',
  install_dir: datadir / 'glib-2.0'/ 'schemas'
)

foreach schema : schemas
  install_data(schema + '.gschema.xml',
    rename: 'app.drey.Highscore.' + schema + '.gschema.xml',
    install_dir: datadir / 'glib-2.0'/ 'schemas'
  )
endforeach

foreach platform : platform_schemas
  install_data('platforms' / platform + '.gschema.xml',
    rename: 'app.drey.Highscore.platforms.' + platform + '.gschema.xml',
    install_dir: datadir / 'glib-2.0'/ 'schemas'
  )
endforeach

compile_schemas = find_program('glib-compile-schemas', required: false)

if compile_schemas.found()
  test('Validate schema files',
    compile_schemas,
    args: ['--strict', '--dry-run', meson.current_source_dir()]
  )

  test('Validate platform schema files',
    compile_schemas,
    args: ['--strict', '--dry-run', meson.current_source_dir() / 'platforms']
  )
endif
