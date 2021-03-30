sed = find_program ('sed')

# TODO Game titles in the gameinfo file are meant to be localized
playstation_gameinfo = custom_target (
  'playstation.gameinfo.xml',
  output: 'playstation.gameinfo.xml',
  input: 'playstation.gameinfo.xml.in',
  command: [sed, '-e', 's|<_title>|<title>|g;s|</_title>|</title>|g', '@INPUT@'],
  capture: true
)

playstation_resources = gnome.compile_resources(
  'playstation',
  'playstation.gresource.xml',
  dependencies: playstation_gameinfo,
  c_name: 'playstation_resources'
)
