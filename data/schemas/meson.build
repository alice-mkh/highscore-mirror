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

install_data('app.drey.Highscore.gschema.xml',
  install_dir: datadir / 'glib-2.0'/ 'schemas'
)

foreach platform : platform_settings
  install_data(platform + '.gschema.xml',
    rename: 'app.drey.Highscore.' + platform + '.gschema.xml',
    install_dir: datadir / 'glib-2.0'/ 'schemas'
  )
endforeach

compile_schemas = find_program('glib-compile-schemas', required: false)

if compile_schemas.found()
  test('Validate platform schema files',
    compile_schemas,
    args: ['--strict', '--dry-run', meson.current_source_dir()]
  )
endif
