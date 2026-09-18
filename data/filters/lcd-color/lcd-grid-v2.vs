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

#if defined(PLATFORM_IS_ATARI_LYNX)
#define PROFILE ATARI_LYNX_PROFILE

#elif defined(PLATFORM_IS_GAME_BOY_ADVANCE)
#define PROFILE GAME_BOY_ADVANCE_PROFILE

#elif defined(PLATFORM_IS_GAME_BOY_ADVANCE_AGS101)
#define PROFILE GAME_BOY_ADVANCE_AGS101_PROFILE

#elif defined(PLATFORM_IS_GAME_BOY_ADVANCE_DARK)
#define PROFILE GAME_BOY_ADVANCE_DARK_PROFILE

#elif defined(PLATFORM_IS_GAME_BOY_COLOR)
#define PROFILE GAME_GEAR_PROFILE

#elif defined(PLATFORM_IS_NINTENDO_DS)
#define PROFILE NINTENDO_DS_PROFILE

#elif defined(PLATFORM_IS_NINTENDO_DS_LITE)
#define PROFILE NINTENDO_DS_LITE_PROFILE

#elif defined(PLATFORM_IS_NEO_GEO_POCKET_COLOR)
#define PROFILE NEO_GEO_POCKET_COLOR_PROFILE

#elif defined(PLATFORM_IS_WONDERSWAN_COLOR)
#define PROFILE WONDERSWAN_COLOR_PROFILE

#else
#define PROFILE mat4( \
  0.75, 0.0,  0.0,  2.2, \
  0.0,  0.75, 0.0,  2.2, \
  0.0,  0.0,  0.75, 0.0, \
  0.0,  0.0,  0.0,  1.5 \
);

#endif

void hs_main() {
  // transpose() requires a newer GLSL version
  vec3 redSubpixel   = vec3(PROFILE[0].r, PROFILE[1].r, PROFILE[2].r);
  vec3 greenSubpixel = vec3(PROFILE[0].g, PROFILE[1].g, PROFILE[2].g);
  vec3 blueSubpixel  = vec3(PROFILE[0].b, PROFILE[1].b, PROFILE[2].b);

  gamma    = PROFILE[0].w;
  outGamma = PROFILE[1].w;
  bgr      = PROFILE[2].w;
  gain     = PROFILE[3].w;

  vec3 cred   = pow(redSubpixel,   vec3(1.0));
  vec3 cgreen = pow(greenSubpixel, vec3(1.0));
  vec3 cblue  = pow(blueSubpixel,  vec3(1.0));

  colorMatrix = mat3(cred, cgreen, cblue);
}