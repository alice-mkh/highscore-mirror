if get_option('tests')

tests = [
  'utils/test-analog-utils',
  'utils/test-time-utils',
  'utils/test-title-utils',
]

test_env = {
  'G_DEBUG': 'gc-friendly,fatal-warnings',
  'G_ENABLE_DIAGNOSTIC': '1',
  'G_TEST_BUILDDIR': meson.current_build_dir(),
  'G_TEST_SRCDIR': meson.current_source_dir(),
  'LANG': 'C',
  'GDK_DEBUG': 'no-portals',
  'GDK_DISABLE': 'vulkan',
  'GIO_USE_VFS': 'local',
  'GSETTINGS_BACKEND': 'memory',
  'GSETTINGS_SCHEMA_DIR': meson.project_build_root() / 'data' / 'schemas',
  'GTK_A11Y': 'test',
  'MALLOC_CHECK_': '2',
  'NO_AT_BRIDGE': '1'
}

foreach test : tests
  test(
    test,
    executable(
      '@0@'.format(fs.name(test)),
      '@0@.vala'.format(test),
      c_args: highscore_c_args,
      vala_args: highscore_vala_args,
      dependencies: highscore_dep,
    ),
    env: test_env,
    protocol: 'tap',
  )
endforeach

endif
