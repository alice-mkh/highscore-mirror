project('highscore', ['c', 'vala'],
          version: '0.1.0',
    meson_version: '>= 0.62.0',
  default_options: [ 'warning_level=2', 'werror=false', ],
)

vcs_tag = run_command('git', 'rev-parse', '--short', 'HEAD', check: false).stdout().strip()

if get_option('profile') == 'development'
  profile = 'Devel'
  name_suffix = ' (Development)'
  if vcs_tag == ''
    version_suffix = '-devel'
  else
    version_suffix = '-@0@'.format (vcs_tag)
  endif
  application_id = 'app.drey.Highscore.Devel'
  application_path = '/app/drey/Highscore/Devel'
else
  profile = ''
  name_suffix = ''
  version_suffix = ''
  application_id = 'app.drey.Highscore'
  application_path = '/app/drey/Highscore'
endif

cc = meson.get_compiler('c')
valac = meson.get_compiler('vala')

prefix = get_option('prefix')
bindir = prefix / get_option('bindir')
libdir = prefix / get_option('libdir')
libexecdir = prefix / get_option('libexecdir')
datadir = prefix / get_option('datadir')
localedir = prefix / get_option ('localedir')

srcdir = meson.project_source_root () / 'src'
vapidir = meson.project_source_root () / 'vapi'

config_h = configuration_data()
config_h.set_quoted('APPLICATION_ID', application_id)
config_h.set_quoted('GETTEXT_PACKAGE', meson.project_name())
config_h.set_quoted('GNOMELOCALEDIR', localedir)
config_h.set_quoted('VERSION', meson.project_version())
config_h.set_quoted('VERSION_SUFFIX', version_suffix)
config_h.set_quoted('VCS_TAG', vcs_tag)
config_h.set_quoted('PROFILE', profile)
config_h.set_quoted('CORES_DIR', libdir / 'highscore' / 'cores')
config_h.set_quoted('DATA_DIR', datadir / 'highscore')
config_h.set_quoted('RUNNER_PATH', libexecdir / 'highscore-runner')

configure_file(output: 'config.h', configuration: config_h)

config_dep = valac.find_library('config', dirs: srcdir)

confinc = include_directories('.')

i18n = import('i18n')
gnome = import('gnome')
fs = import('fs')
python = import('python')

gee = dependency('gee-0.8')
gio = dependency('gio-2.0', version: '>= 2.80')
gio_unix = dependency('gio-unix-2.0', version: '>= 2.80')
gmodule = dependency('gmodule-2.0')
gst = dependency('gstreamer-1.0')
gst_app = dependency('gstreamer-app-1.0')
gst_audio = dependency('gstreamer-audio-1.0')
gtk = dependency('gtk4', version: '>= 4.23.3')
libadwaita = dependency('libadwaita-1', version: '>= 1.10.beta')
libhighscore = dependency('highscore-1')
libmanette = dependency('manette-1', version: '>= 1.0.alpha')
librsvg = dependency('librsvg-2.0')
libmirage = dependency('libmirage', version: '>= 3.3.2')
libfeedback = dependency('libfeedback-0.0', version: '>= 0.6.0')
libarchive = dependency('libarchive')
sqlite = dependency('sqlite3')
epoxy = dependency('epoxy')
egl = dependency('egl')
gl = dependency('gl')
vulkan = dependency('vulkan')
glycin = dependency('glycin-2')
glycin_gtk = dependency('glycin-gtk4-2')
json_glib = dependency('json-glib-1.0')
m = cc.find_library('m', required : false)
gtk_ext = valac.find_library('gtk-ext', dirs: vapidir)
posix_ext = valac.find_library('posix-ext', dirs: vapidir)

python3 = python.find_installation('python3')

# FIXME: Remove this once meson is fixed
add_global_arguments('-w', language: 'c')

add_global_arguments(
  '-DGETTEXT_PACKAGE="@0@"'.format(meson.project_name()),
  language: 'c'
)

add_global_arguments(
  '--vapidir=@0@'.format(vapidir),
  language: 'vala'
)

subdir('data')
subdir('help')
subdir('src')
subdir('po')
subdir('tests')

gnome.post_install(
     glib_compile_schemas: true,
    gtk_update_icon_cache: true,
  update_desktop_database: true,
)

summary(
  {
    'Profile': get_option('profile'),
    'Tests': get_option('tests'),
  }, section: 'Options')
