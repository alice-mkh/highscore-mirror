plugins = [
  'nintendo-ds',
  'playstation',
  'sega-cd',
  'sega-saturn',
  'turbografx-cd',
  'virtual-boy',
  'wii',
]

foreach plugin_name : plugins
  if get_option (plugin_name +'-plugin')
    subdir (plugin_name)
  endif
endforeach
