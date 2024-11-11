ntsc_files = [
  'ntsc-pass1.fs',
  'ntsc-pass1.vs',
  'ntsc-pass2.fs',
  'ntsc-pass2.vs',
  'ntsc-pass3.fs',
  'ntsc-pass3.vs',
]

ntsc_phases = {
  'auto':   ['-1', 'Auto'],
  '2phase': ['2',  '2-phase'],
  '3phase': ['3',  '3-phase'],
}

ntsc_variants = {
  # Variant: artifacting, fringing, saturation, monochrome, display name
  'svideo':     [ '0.0', '0.0', '1.0', 'false', 'S-Video'    ],
  'composite':  [ '1.0', '1.0', '1.0', 'false', 'Composite'  ],
  'monochrome': [ '0.0', '0.0', '0.0', 'true',  'Monochrome' ],
}

foreach phase_name, phase_values : ntsc_phases
  n_phases = phase_values[0]
  phase_display_name = phase_values[1]

  foreach variant, variant_values : ntsc_variants
    artifacting = variant_values[0]
    fringing = variant_values[1]
    saturation = variant_values[2]
    monochrome = variant_values[3]
    variant_display_name = variant_values[4]

    ntsc_filter_conf = configuration_data()

    ntsc_filter_conf.set('phase_name', phase_name)
    ntsc_filter_conf.set('n_phases', n_phases)
    ntsc_filter_conf.set('phase_display_name', phase_display_name)

    ntsc_filter_conf.set('variant', variant)
    ntsc_filter_conf.set('artifacting', artifacting)
    ntsc_filter_conf.set('fringing', fringing)
    ntsc_filter_conf.set('saturation', saturation)
    ntsc_filter_conf.set('monochrome', monochrome)
    ntsc_filter_conf.set('variant_display_name', variant_display_name)

    ntsc_files += configure_file(
      input: 'ntsc.filter.in',
      output: 'ntsc-@0@-@1@.filter'.format(phase_name, variant),
      configuration: ntsc_filter_conf
    )
  endforeach
endforeach

install_data (ntsc_files,
  install_dir: datadir / 'highscore' / 'filters' / 'ntsc'
)
