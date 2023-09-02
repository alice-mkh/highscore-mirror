shared_sources = files([
  'input-data.vala',
  'memfd-util.c',
  'platform-server-factory.vala',
  'shared-input-buffer.vala',
  'shared-video-buffer.vala',
  'util.vala',
])

shared_deps = [
  config_dep,
  libhighscore,
  valac.find_library('posix-ext', dirs: vapidir),
  cc.find_library('m', required : false),
]