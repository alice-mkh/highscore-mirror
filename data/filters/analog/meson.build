analog_files = [
  'analog.license',
  'composite-pass1.fs',
  'composite-pass2.fs',
  'crt-rgb-ntsc.filter',
  'crt-rgb-pal.filter',
  'lowpass.fs',
  'rgb.filter',
  'rgb.fs',
  'rgb2yuv.fs',
]

ntsc_variants = {
  # Variant: width, lowpass strength, mode, blurry, display name

  'generic':     [ '1280px', '0', '0', 'false', 'Generic' ],
  'atari-2600':  [ '1280px', '0', '1', 'true',  'Atari 2600' ],
  'atari-7800':  [ '1280px', '1', '2', 'true',  'Atari 7800' ],
  'sega-8bit':   [ '500%',   '0', '3', 'false', 'Sega 8-bit' ],
  'mega-drive':  [ '1392px', '2', '4', 'false', 'Mega Drive' ],
  'sega-32x':    [ '1392px', '3', '5', 'false', 'Sega 32X' ],
  'sega-saturn': [ '1280px', '3', '6', 'false', 'Sega Saturn' ],
  'nes':         [ '1280px', '0', '7', 'false', 'NES' ],
  'super-nes':   [ '1280px', '2', '8', 'false', 'Super NES' ],
}

pal_variants = {
  # Variant: width, lowpass strength, mode, blurry, display name

  'generic':     [ '1920px', '0', '0', 'false', 'Generic' ],
  'atari-2600':  [ '1920px', '0', '1', 'true',  'Atari 2600' ],
  'atari-7800':  [ '1920px', '1', '2', 'true',  'Atari 7800' ],
  'sega-8bit':   [ '600%',   '0', '3', 'false', 'Sega 8-bit' ],
  'mega-drive':  [ '1920px', '0', '4', 'false', 'Mega Drive' ],
  'sega-32x':    [ '1920px', '0', '5', 'false', 'Sega 32X' ],
  'sega-saturn': [ '1920px', '0', '6', 'false', 'Sega Saturn' ],
  'nes':         [ '1920px', '0', '7', 'false', 'NES' ],
  'super-nes':   [ '1920px', '2', '8', 'false', 'Super NES' ],
}

foreach variant, variant_values : ntsc_variants
  width = variant_values[0]
  lowpass_strength = variant_values[1]
  mode = variant_values[2]
  blurry = variant_values[3]
  display_name = variant_values[4]

  ntsc_filter_conf = configuration_data()
  ntsc_filter_conf.set('width', width)
  ntsc_filter_conf.set('lowpass_strength', lowpass_strength)
  ntsc_filter_conf.set('mode', mode)
  ntsc_filter_conf.set('blurry', blurry)
  ntsc_filter_conf.set('display_name', 'NTSC (@0@)'.format(display_name))
  ntsc_filter_conf.set('display_name_crt', 'NTSC, @0@'.format(display_name))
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
  lowpass_strength = variant_values[1]
  mode = variant_values[2]
  blurry = variant_values[3]
  display_name = variant_values[4]

  pal_filter_conf = configuration_data()
  pal_filter_conf.set('width', width)
  pal_filter_conf.set('lowpass_strength', lowpass_strength)
  pal_filter_conf.set('mode', mode)
  pal_filter_conf.set('blurry', blurry)
  pal_filter_conf.set('display_name', 'PAL (@0@)'.format(display_name))
  pal_filter_conf.set('display_name_crt', 'PAL, @0@'.format(display_name))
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
