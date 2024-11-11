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

foreach phase_name, phase_values : ntsc_phases
  n_phases = phase_values[0]
  phase_display_name = phase_values[1]

  ntsc_filter_conf = configuration_data()
  ntsc_filter_conf.set('phase_name', phase_name)
  ntsc_filter_conf.set('n_phases', n_phases)
  ntsc_filter_conf.set('phase_display_name', phase_display_name)

  ntsc_files += configure_file(
    input: 'ntsc.filter.in',
    output: 'ntsc-@0@.filter'.format(phase_name),
    configuration: ntsc_filter_conf
  )
endforeach

install_data (ntsc_files,
  install_dir: datadir / 'highscore' / 'filters' / 'ntsc'
)
