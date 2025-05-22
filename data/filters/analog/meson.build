analog_files = [
  'analog.license',
  'composite-pass1.fs',
  'composite-pass2.fs',
  'crt-rgb-ntsc.filter',
  'crt-rgb-pal.filter',
  'rgb.filter',
  'rgb-pass1.fs',
  'rgb-pass2.fs',
]

ntsc_variants = {
  # Variant: width, max width, filter, mode, simulate crosstalk, blurry, display name

  'generic':     [ '1280px', 'none',   'nearest', '0', 'false', 'false', 'Generic' ],
  'atari-2600':  [ '1280px', 'none',   'nearest', '1', 'false', 'true',  'Atari 2600' ],
  'atari-7800':  [ '1280px', 'none',   'linear',  '2', 'true',  'true',  'Atari 7800' ],
  'sega-8bit':   [ '500%',   'none',   'nearest', '3', 'false', 'false', 'Sega 8-bit' ],
  'mega-drive':  [ '1280px', 'none',   'linear',  '4', 'false', 'false', 'Mega Drive' ],
  'sega-saturn': [ '1280px', 'none',   'linear',  '5', 'false', 'false', 'Sega Saturn' ],
  'nes':         [ '500%',   '1280px', 'nearest', '6', 'false', 'false', 'NES' ],
}

pal_variants = {
  # Variant: width, max width, filter, mode, simulate crosstalk, blurry, display name

  'generic':     [ '1920px', 'none',   'nearest', '0', 'false', 'false', 'Generic' ],
  'atari-2600':  [ '1920px', 'none',   'nearest', '1', 'false', 'true',  'Atari 2600' ],
  'atari-7800':  [ '1920px', 'none',   'linear',  '2', 'true',  'true',  'Atari 7800' ],
  'sega-8bit':   [ '1920px', 'none',   'nearest', '3', 'false', 'false', 'Sega 8-bit' ],
  'mega-drive':  [ '600%',   'none',   'nearest', '4', 'false', 'false',  'Mega Drive' ],
  'sega-saturn': [ '1920px', 'none',   'nearest', '5', 'false', 'false',  'Sega Saturn' ],
  'nes':         [ '600%',   '1920px', 'nearest', '6', 'false', 'false', 'NES' ],
}

foreach variant, variant_values : ntsc_variants
  width = variant_values[0]
  max_width = variant_values[1]
  filter = variant_values[2]
  mode = variant_values[3]
  simulate_crosstalk = variant_values[4]
  blurry = variant_values[5]
  display_name = variant_values[6]

  ntsc_filter_conf = configuration_data()
  ntsc_filter_conf.set('width', width)
  ntsc_filter_conf.set('max_width', max_width)
  ntsc_filter_conf.set('filter', filter)
  ntsc_filter_conf.set('mode', mode)
  ntsc_filter_conf.set('simulate_crosstalk', simulate_crosstalk)
  ntsc_filter_conf.set('blurry', blurry)
  ntsc_filter_conf.set('display_name', 'NTSC (@0@)'.format(display_name))
  ntsc_filter_conf.set('pal', 'false')
  ntsc_filter_conf.set('colorspace', '2')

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
endforeach

foreach variant, variant_values : pal_variants
  width = variant_values[0]
  max_width = variant_values[1]
  filter = variant_values[2]
  mode = variant_values[3]
  simulate_crosstalk = variant_values[4]
  blurry = variant_values[5]
  display_name = variant_values[6]

  pal_filter_conf = configuration_data()
  pal_filter_conf.set('width', width)
  pal_filter_conf.set('max_width', max_width)
  pal_filter_conf.set('filter', filter)
  pal_filter_conf.set('mode', mode)
  pal_filter_conf.set('simulate_crosstalk', simulate_crosstalk)
  pal_filter_conf.set('blurry', blurry)
  pal_filter_conf.set('display_name', 'PAL (@0@)'.format(display_name))
  pal_filter_conf.set('pal', 'true')
  pal_filter_conf.set('colorspace', '1')

  if variant == 'generic'
    variant_str = ''
  else
    variant_str = '-@0@'.format(variant)
  endif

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
