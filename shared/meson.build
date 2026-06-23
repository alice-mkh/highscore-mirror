shared_sources = files([
  'dmabuf.c',
  'dmabuf.vala',
  'memfd-util.c',
  'platform-server-factory.vala',
  'util.vala',
])

shared_deps = [
  config_dep,
  libhighscore,
  egl,
  epoxy,
  gl,
  valac.find_library('posix-ext', dirs: vapidir),
  cc.find_library('m', required : false),
]
