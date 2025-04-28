filters = [
  'aann',
  'bicubic',
  'composite',
  'crt-cyclon',
  'lcd-monochrome',
  'nearest',
  'shared',
  'xbrz',
]

foreach filter : filters
  install_subdir(filter,
    install_dir: datadir / 'highscore' / 'filters'
  )
endforeach

subdir('lcd-color')
