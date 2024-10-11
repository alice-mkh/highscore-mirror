lcd_color_files = [
  'lcd-grid-v2.fs',
]

lcd_color_variants = {
  # Variant: rr, gg, bb, gain, gamma, bgr, display name

  # Platform-specific versions
  'gbc':         [ '1.0',  '1.0',  '1.0',  '1.0', '1.6', 'false', 'Game Boy Color' ],
  'gba':         [ '1.0',  '1.0',  '1.0',  '1.0', '2.6', 'true',  'Game Boy Advance' ],
  'gba-backlit': [ '1.0',  '1.0',  '1.0',  '1.0', '2.2', 'false', 'Game Boy Advance SP, Backlit' ],
  'ds':          [ '1.0',  '1.0',  '1.0',  '1.0', '2.2', 'false', 'Nintendo DS' ],

  # Generic fallbacks
  'rgb': [ '0.75', '0.75', '0.75', '1.5', '2.2', 'false', 'RGB' ],
  'bgr': [ '0.75', '0.75', '0.75', '1.5', '2.2', 'true',  'BGR' ],
}

foreach variant, variant_values : lcd_color_variants
  rr = variant_values[0]
  gg = variant_values[1]
  bb = variant_values[2]
  gain = variant_values[3]
  gamma = variant_values[4]
  bgr = variant_values[5]
  display_name = variant_values[6]

  lcd_color_filter_conf = configuration_data()
  lcd_color_filter_conf.set('rr', rr)
  lcd_color_filter_conf.set('gg', gg)
  lcd_color_filter_conf.set('bb', bb)
  lcd_color_filter_conf.set('gain', gain)
  lcd_color_filter_conf.set('gamma', gamma)
  lcd_color_filter_conf.set('bgr', bgr)
  lcd_color_filter_conf.set('display_name', display_name)

  lcd_color_files += configure_file(
    input: 'lcd-color.filter.in',
    output: 'lcd-color-@0@.filter'.format(variant),
    configuration: lcd_color_filter_conf
  )
endforeach

install_data (lcd_color_files,
  install_dir: datadir / 'highscore' / 'filters' / 'lcd-color'
)
