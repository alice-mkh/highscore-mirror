#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

#include <video-filter/lcd-color-correction.inc>

uniform bool u_isGBA;
uniform int u_gbaColorCorrectionMode;

#define COLOR_CORRECTION_AGS101   0
#define COLOR_CORRECTION_ORIGINAL 1
#define COLOR_CORRECTION_DARK     2

vec4 hs_main(vec2 uv) {
  vec4 color = hs_texture(u_source, uv);

  if (u_correctColors) {
    if (u_isGBA) {
      if (u_gbaColorCorrectionMode == COLOR_CORRECTION_ORIGINAL)
        return correct_color(color, GAME_BOY_ADVANCE_PROFILE);

      if (u_gbaColorCorrectionMode == COLOR_CORRECTION_DARK)
        return correct_color(color, GAME_BOY_ADVANCE_DARK_PROFILE);

      if (u_gbaColorCorrectionMode == COLOR_CORRECTION_AGS101)
        return correct_color(color, GAME_BOY_ADVANCE_AGS101_PROFILE);
    }

    return correct_color(color, GAME_BOY_COLOR_PROFILE);
  }

  return color;
}

#endif