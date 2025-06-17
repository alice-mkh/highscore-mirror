lcd_color_files = [
  'lcd-grid-v2-horiz.fs',
  'lcd-grid-v2-vert.fs',
  'lcd-grid-v2.fs',
  'lcd-grid-v2.vs',
  'lcd-vertical-blend.fs',
  'lcd-game-gear.filter',
]

lcd_color_variants = {
  # Variant:                  response time, mode, display name
  'atari-lynx':               [ '0.333', '1',  'Atari Lynx' ],
  # Game Gear is specified separately as it has an additional step
  'game-boy-color':           [ '0.333', '3',  'Game Boy Color' ],
  'game-boy-advance':         [ '0.333', '4',  'Game Boy Advance' ],
  'game-boy-advance-dark':    [ '0.333', '5',  'Game Boy Advance (Dark)' ],
  'game-boy-advance-ags101':  [ '0.333', '6',  'Game Boy Advance (AGS101)' ],
  'nintendo-ds':              [ '0.333', '7',  'Nintendo DS' ],
  'nintendo-ds-lite':         [ '0.333', '8',  'Nintendo DS Lite' ],
  'neo-geo-pocket-color':     [ '0.333', '9',  'Neo Geo Pocket Color' ],
  'wonderswan-color':         [ '0.333', '10', 'WonderSwan Color' ],
}

foreach variant, variant_values : lcd_color_variants
  response_time = variant_values[0]
  mode = variant_values[1]
  display_name = variant_values[2]

  lcd_color_filter_conf = configuration_data()
  lcd_color_filter_conf.set('response_time', response_time)
  lcd_color_filter_conf.set('mode', mode)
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
