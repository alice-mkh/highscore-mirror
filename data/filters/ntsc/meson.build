ntsc_files = [
  'ntsc-pass1.fs',
  'ntsc-pass1.vs',
  'ntsc-pass2.fs',
  'ntsc-pass2.vs',
  'ntsc-pass3.fs',
  'ntsc-pass3.vs',
]

ntsc_phases = {
  # Phases: buffer width
  '2': 1280,
  '3': 1024,
}

ntsc_variants = {
  # Variant: artifacting, fringing, saturation, monochrome, display name
  'svideo':     [ '0.0', '0.0', '1.0', 'false', 'S-Video'    ],
  'composite':  [ '1.0', '1.0', '1.0', 'false', 'Composite'  ],
  'monochrome': [ '0.0', '0.0', '0.0', 'true',  'Monochrome' ],
}

foreach phases, width : ntsc_phases
  foreach variant, variant_values : ntsc_variants
    artifacting = variant_values[0]
    fringing = variant_values[1]
    saturation = variant_values[2]
    monochrome = variant_values[3]
    display_name = variant_values[4]

    ntsc_filter_conf = configuration_data()
    ntsc_filter_conf.set('phases', phases)
    ntsc_filter_conf.set('width', width)
    ntsc_filter_conf.set('variant', variant)
    ntsc_filter_conf.set('artifacting', artifacting)
    ntsc_filter_conf.set('fringing', fringing)
    ntsc_filter_conf.set('saturation', saturation)
    ntsc_filter_conf.set('monochrome', monochrome)
    ntsc_filter_conf.set('display_name', display_name)

    ntsc_files += configure_file(
      input: 'ntsc.filter.in',
      output: 'ntsc-@0@phase-@1@.filter'.format(phases, variant),
      configuration: ntsc_filter_conf
    )
  endforeach
endforeach

install_data (ntsc_files,
  install_dir: datadir / 'highscore' / 'filters' / 'ntsc'
)
