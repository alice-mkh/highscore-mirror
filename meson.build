project('highscore', ['c', 'vala'],
          version: '0.1.0',
    meson_version: '>= 0.62.0',
  default_options: [ 'warning_level=2', 'werror=false', ],
)

if get_option('profile') == 'development'
  profile = 'Devel'
  name_suffix = ' (Development)'
  vcs_tag = run_command('git', 'rev-parse', '--short', 'HEAD').stdout().strip()
  if vcs_tag == ''
    version_suffix = '-devel'
  else
    version_suffix = '-@0@'.format (vcs_tag)
  endif
  application_id = 'org.gnome.World.Highscore2.Devel'
  application_path = '/org/gnome/World/Highscore2/Devel'
else
  profile = ''
  name_suffix = ''
  version_suffix = ''
  application_id = 'org.gnome.World.Highscore2'
  application_path = '/org/gnome/World/Highscore2'
endif

cc = meson.get_compiler('c')
valac = meson.get_compiler('vala')

prefix = get_option('prefix')
bindir = prefix / get_option('bindir')
libdir = prefix / get_option('libdir')
datadir = prefix / get_option('datadir')
localedir = prefix / get_option ('localedir')

srcdir = meson.project_source_root () / 'src'
vapidir = meson.project_source_root () / 'vapi'

config_h = configuration_data()
config_h.set_quoted('APPLICATION_ID', application_id)
config_h.set_quoted('GETTEXT_PACKAGE', meson.project_name())
config_h.set_quoted('GNOMELOCALEDIR', localedir)
config_h.set_quoted('VERSION', '@0@@1@'.format (meson.project_version(), version_suffix))
config_h.set_quoted('CORES_DIR', libdir / 'highscore' / 'cores')

configure_file(output: 'config.h', configuration: config_h)

config_dep = valac.find_library('config', dirs: srcdir)

confinc = include_directories('.')

i18n = import('i18n')
gnome = import('gnome')

gio = dependency('gio-2.0')
gmodule = dependency ('gmodule-2.0')
gtk = dependency('gtk4')
gee = dependency ('gee-0.8')
libadwaita = dependency('libadwaita-1', version: '>= 1.4.beta')
libhighscore = dependency('highscore-1')
libmanette = dependency ('manette-0.2', version: '>= 0.2.0')

subdir('data')
subdir('src')
subdir('po')

gnome.post_install(
     glib_compile_schemas: true,
    gtk_update_icon_cache: true,
  update_desktop_database: true,
)