analog_files = [
  'analog.license',
  'composite-pass1.fs',
  'composite-pass2.fs',
  'crt-rgb.filter',
  'lowpass.fs',
  'rgb.filter',
  'rgb.fs',
  'rgb2yuv.fs',
]

composite_variants = {
  # Variant: ntsc_width, pal_width, display name
  'generic':     [ '1280px', '1920px', 'Generic' ],
  'sega-8bit':   [ '1420px', '1920px', 'Sega 8-bit' ],
  'mega-drive':  [ '1392px', '1920px', 'Mega Drive' ],
}

foreach variant, variant_values : composite_variants
  ntsc_width = variant_values[0]
  pal_width = variant_values[1]
  display_name = variant_values[2]

  ntsc_filter_conf = configuration_data()
  ntsc_filter_conf.set('width', ntsc_width)
  ntsc_filter_conf.set('display_name', 'NTSC (@0@)'.format(display_name))
  ntsc_filter_conf.set('display_name_crt', 'NTSC, @0@'.format(display_name))

  pal_filter_conf = configuration_data()
  pal_filter_conf.set('width', pal_width)
  pal_filter_conf.set('display_name', 'PAL (@0@)'.format(display_name))
  pal_filter_conf.set('display_name_crt', 'PAL, @0@'.format(display_name))

  if variant == 'generic'
    variant_str = ''
  else
    variant_str = '-@0@'.format(variant)
  endif

  analog_files += configure_file(
    input: 'composite.filter.in',
    output: 'ntsc@0@.filter'.format(variant_str),
    configuration: ntsc_filter_conf
  )

  analog_files += configure_file(
    input: 'crt-composite.filter.in',
    output: 'crt-ntsc@0@.filter'.format(variant_str),
    configuration: ntsc_filter_conf
  )

  analog_files += configure_file(
    input: 'composite.filter.in',
    output: 'pal@0@.filter'.format(variant_str),
    configuration: pal_filter_conf
  )

  analog_files += configure_file(
    input: 'crt-composite.filter.in',
    output: 'crt-pal@0@.filter'.format(variant_str),
    configuration: pal_filter_conf
  )
endforeach

install_data (analog_files,
  install_dir: datadir / 'highscore' / 'filters' / 'analog'
)
