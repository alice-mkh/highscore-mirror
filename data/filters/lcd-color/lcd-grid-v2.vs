// #define VBA_COLD

out float gamma;
out float outGamma;
out float gain;
out float bgr;
out mat3 colorMatrix;

#include <video-filter/lcd-color-correction.inc>

mat4 getProfile() {
  // Layout:
  // The 3x3 matrix is RGB transform
  // Last column: Gamma, OutGamma, 1.0 is BGR else 0.0
  // Last row: all 0
  // Last element: Gain

  if (u_platform == PLATFORM_ATARI_LYNX)
    return ATARI_LYNX_PROFILE;

  if (u_platform == PLATFORM_GAME_BOY_ADVANCE)
    return GAME_BOY_ADVANCE_PROFILE;

  if (u_platform == PLATFORM_GAME_BOY_ADVANCE_AGS101)
    return GAME_BOY_ADVANCE_AGS101_PROFILE;

  if (u_platform == PLATFORM_GAME_BOY_ADVANCE_DARK)
    return GAME_BOY_ADVANCE_DARK_PROFILE;

  if (u_platform == PLATFORM_GAME_BOY_COLOR)
    return GAME_BOY_COLOR_PROFILE;

  if (u_platform == PLATFORM_GAME_GEAR)
    return GAME_GEAR_PROFILE;

  if (u_platform == PLATFORM_NINTENDO_DS)
    return NINTENDO_DS_PROFILE;

  if (u_platform == PLATFORM_NINTENDO_DS_LITE)
    return NINTENDO_DS_LITE_PROFILE;

  if (u_platform == PLATFORM_NEO_GEO_POCKET_COLOR)
    return NEO_GEO_POCKET_COLOR_PROFILE;

  if (u_platform == PLATFORM_WONDERSWAN_COLOR)
    return WONDERSWAN_COLOR_PROFILE;

  return mat4(
    0.75, 0.0,  0.0,  2.2,
    0.0,  0.75, 0.0,  2.2,
    0.0,  0.0,  0.75, 0.0,
    0.0,  0.0,  0.0,  1.5
  );
}

void hs_main() {
  mat4 profile = getProfile();

  // transpose() requires a newer GLSL version
  vec3 redSubpixel   = vec3(profile[0].r, profile[1].r, profile[2].r);
  vec3 greenSubpixel = vec3(profile[0].g, profile[1].g, profile[2].g);
  vec3 blueSubpixel  = vec3(profile[0].b, profile[1].b, profile[2].b);

  gamma    = profile[0].w;
  outGamma = profile[1].w;
  bgr      = profile[2].w;
  gain     = profile[3].w;

  vec3 cred   = pow(redSubpixel,   vec3(1.0));
  vec3 cgreen = pow(greenSubpixel, vec3(1.0));
  vec3 cblue  = pow(blueSubpixel,  vec3(1.0));

  colorMatrix = mat3(cred, cgreen, cblue);
}