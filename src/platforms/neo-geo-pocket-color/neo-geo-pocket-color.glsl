#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

#include <video-filter/lcd-color-correction.inc>

vec4 hs_main(vec2 uv) {
  vec4 color = hs_texture(u_source, uv);

  if (u_correctColors)
    return correct_color(color, NEO_GEO_POCKET_COLOR_PROFILE);

  return color;
}

#endif