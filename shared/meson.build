shared_sources = files([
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
