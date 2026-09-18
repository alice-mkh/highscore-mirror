#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

uniform int u_colorCorrectionMode;

#include <video-filter/lcd-monochrome-colors.inc>

#define COLOR_CORRECTION_DMG    0
#define COLOR_CORRECTION_POCKET 1
#define COLOR_CORRECTION_LIGHT  2

#define display_gamma_mono 1.6

vec4 hs_main(vec2 uv) {
  vec4 rgba = hs_texture(u_source, uv);

  if (u_correctColors) {
    mat4 profile;

    if (u_colorCorrectionMode == COLOR_CORRECTION_DMG)
      profile = GAME_BOY_PROFILE;
    else if (u_colorCorrectionMode == COLOR_CORRECTION_POCKET)
      profile = GAME_BOY_POCKET_PROFILE;
    else
      profile = GAME_BOY_LIGHT_PROFILE;

    rgba = apply_colors(rgba, profile);
  }

  return rgba;
}

#endif