highscore_databases = [
  'atari-7800-controllers',
  'atari-lynx-rotation',
  'game-boy-gba-games',
  'master-system-accessories',
  'master-system-fm-audio',
  'nes-game-data',
  'nintendo-64-game-data-crc',
  'nintendo-64-game-data-md5',
  'nintendo-ds-screen-gap',
  'playstation-controllers',
  'playstation-disc-sets',
  'playstation-missing-ids',
  'playstation-quirks',
  'playstation-sbi-games',
  'super-game-boy-multitap',
  'supergrafx-games',
  'super-nes-multitap',
  'super-nes-title-overrides',
]

strip_json = meson.project_source_root () / 'build-aux' / 'strip-json.py'

foreach database : highscore_databases
  custom_target('@0@.json'.format(database),
    input: '@0@.json.in'.format(database),
    output: '@0@.json'.format(database),
    command: [python3, strip_json, '@CURRENT_SOURCE_DIR@', '@OUTDIR@', '@INPUT@'],
    install: true,
    install_dir: datadir / 'highscore' / 'databases'
  )
endforeach
