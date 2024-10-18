filters = [
  'aann',
  'bicubic',
  'crt-simple',
  'gaussian-blur',
  'lcd-monochrome',
  'nearest',
  'pal',
  'response-time',
  'xbrz',
]

foreach filter : filters
  install_subdir(filter,
    install_dir: datadir / 'highscore' / 'filters'
  )
endforeach

subdir('lcd-color')
subdir('ntsc')
