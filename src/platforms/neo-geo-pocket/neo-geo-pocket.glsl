#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

#include <video-filter/lcd-monochrome-colors.inc>

vec4 hs_main(vec2 uv) {
  vec4 rgba = hs_texture(u_source, uv);

  if (u_correctColors)
    rgba = apply_colors(rgba, NEO_GEO_POCKET_PROFILE);

  return rgba;
}

#endif