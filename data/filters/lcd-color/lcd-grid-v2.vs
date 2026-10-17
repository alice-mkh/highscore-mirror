// #define VBA_COLD

out float gamma;
out float outGamma;
out float gain;
out float bgr;
out mat3 colorMatrix;

#include <video-filter/lcd-color-correction.inc>

// Layout:
// The 3x3 matrix is RGB transform
// Last column: Gamma, OutGamma, 1.0 is BGR else 0.0
// Last row: all 0
// Last element: Gain

#if PLATFORM == PLATFORM_ATARI_LYNX
#define PROFILE ATARI_LYNX_PROFILE

#elif PLATFORM == PLATFORM_GAME_BOY_ADVANCE
#define PROFILE GAME_BOY_ADVANCE_PROFILE

#elif PLATFORM == PLATFORM_GAME_BOY_ADVANCE_AGS101
#define PROFILE GAME_BOY_ADVANCE_AGS101_PROFILE

#elif PLATFORM == PLATFORM_GAME_BOY_ADVANCE_DARK
#define PROFILE GAME_BOY_ADVANCE_DARK_PROFILE

#elif PLATFORM == PLATFORM_GAME_BOY_COLOR
#define PROFILE GAME_GEAR_PROFILE

#elif PLATFORM == PLATFORM_NINTENDO_DS
#define PROFILE NINTENDO_DS_PROFILE

#elif PLATFORM == PLATFORM_NINTENDO_DS_LITE
#define PROFILE NINTENDO_DS_LITE_PROFILE

#elif PLATFORM == PLATFORM_NEO_GEO_POCKET_COLOR
#define PROFILE NEO_GEO_POCKET_COLOR_PROFILE

#elif PLATFORM == PLATFORM_WONDERSWAN_COLOR
#define PROFILE WONDERSWAN_COLOR_PROFILE

#else
#define PROFILE GAME_GEAR_PROFILE

#endif

void hs_main() {
  gamma    = PROFILE[0].w;
  outGamma = PROFILE[1].w;
  bgr      = PROFILE[2].w;
  gain     = PROFILE[3].w;
  colorMatrix = transpose(mat3(PROFILE));
}