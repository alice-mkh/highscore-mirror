if get_option('tests')

tests = {
  'test-analog-utils' : [
    'utils/test-analog-utils.vala',
    srcdir / 'utils/analog-utils.vala',
    srcdir / 'utils/input-direction.vala',
  ],
  'test-time-utils' : [
    'utils/test-time-utils.vala',
    srcdir / 'utils/time-utils.vala',
  ],
  'test-title-utils' : [
    'utils/test-title-utils.vala',
    srcdir / 'utils/file-utils.vala',
    srcdir / 'utils/title-utils.vala',
  ],
}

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

foreach test, sources : tests
  test(
    test,
    executable(test, sources,
      c_args: highscore_c_args,
      vala_args: [highscore_vala_args, '-D', 'TESTS'],
      dependencies: highscore_deps,
    ),
    env: test_env,
    protocol: 'tap',
  )
endforeach

endif
