#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

#include <video-filter/lcd-monochrome-colors.inc>

vec4 hs_main(vec2 uv) {
  vec4 rgba = hs_texture(u_source, uv);

  if (u_correctColors)
    rgba = apply_colors(rgba, WONDERSWAN_PROFILE);

  return rgba;
}

#endif