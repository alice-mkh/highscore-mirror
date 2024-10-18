filters = [
  'aann',
  'bicubic',
  'lcd-monochrome',
  'nearest',
  'pal',
  'shared',
  'xbrz',
]

foreach filter : filters
  install_subdir(filter,
    install_dir: datadir / 'highscore' / 'filters'
  )
endforeach

subdir('lcd-color')
subdir('ntsc')
