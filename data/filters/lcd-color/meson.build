lcd_color_files = [
  'lcd-grid-v2.fs',
  'lcd-grid-v2.vs',
  'lcd-vertical-blend.fs',
  'lcd-game-gear.filter',
]

lcd_color_variants = {
  # Variant: response time, rr, gg, bb, gain, gamma, bgr, display name

  # Platform-specific versions
  'game-boy-color':           [ '0.333', '1.0',  '1.0',  '1.0',  '1.0', '1.6', 'false', 'Game Boy Color' ],
  'game-boy-advance':         [ '0.333', '1.0',  '1.0',  '1.0',  '1.0', '2.6', 'true',  'Game Boy Advance' ],
  'game-boy-advance-backlit': [ '0.333', '1.0',  '1.0',  '1.0',  '1.0', '2.2', 'false', 'Game Boy Advance SP, Backlit' ],
  'neo-geo-pocket-color':     [ '0.333', '1.0',  '1.0',  '1.0',  '1.0', '2.2', 'false', 'Neo Geo Pocket Color' ],
  'nintendo-ds':              [ '0.333', '1.0',  '1.0',  '1.0',  '1.0', '2.2', 'false', 'Nintendo DS' ],
  'wonderswan-color':         [ '0.333', '1.0',  '1.0',  '1.0',  '1.0', '1.6', 'false', 'WonderSwan Color' ],

  # Generic fallbacks
  'rgb':                      [ '0.333', '0.75', '0.75', '0.75', '1.5', '2.2', 'false', 'RGB' ],
  'bgr':                      [ '0.333', '0.75', '0.75', '0.75', '1.5', '2.2', 'true',  'BGR' ],
}

foreach variant, variant_values : lcd_color_variants
  response_time = variant_values[0]
  rr = variant_values[1]
  gg = variant_values[2]
  bb = variant_values[3]
  gain = variant_values[4]
  gamma = variant_values[5]
  bgr = variant_values[6]
  display_name = variant_values[7]

  lcd_color_filter_conf = configuration_data()
  lcd_color_filter_conf.set('response_time', response_time)
  lcd_color_filter_conf.set('rr', rr)
  lcd_color_filter_conf.set('gg', gg)
  lcd_color_filter_conf.set('bb', bb)
  lcd_color_filter_conf.set('gain', gain)
  lcd_color_filter_conf.set('gamma', gamma)
  lcd_color_filter_conf.set('bgr', bgr)
  lcd_color_filter_conf.set('display_name', display_name)

  lcd_color_files += configure_file(
    input: 'lcd-color.filter.in',
    output: 'lcd-@0@.filter'.format(variant),
    configuration: lcd_color_filter_conf
  )
endforeach

install_data (lcd_color_files,
  install_dir: datadir / 'highscore' / 'filters' / 'lcd-color'
)
