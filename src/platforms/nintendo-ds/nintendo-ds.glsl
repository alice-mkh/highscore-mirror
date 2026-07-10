#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

#include <video-filter/lcd-color-correction.inc>

uniform int u_colorCorrectionMode;

#define COLOR_CORRECTION_DS_LITE  0
#define COLOR_CORRECTION_ORIGINAL 1

vec4 hs_main(vec2 uv) {
  vec4 color = hs_texture(u_source, uv);

  if (u_correctColors) {
    if (u_colorCorrectionMode == COLOR_CORRECTION_ORIGINAL)
      return correct_color(color, NINTENDO_DS_PROFILE);

    if (u_colorCorrectionMode == COLOR_CORRECTION_DS_LITE)
      return correct_color(color, NINTENDO_DS_LITE_PROFILE);
  }

  return color;
}

#endif