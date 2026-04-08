// Based on the color correction shader by Pokefan531
// Source: https://pokefan531.tumblr.com/post/766008194709454848/handheld-lcd-shader-projects
// License: Public domain

// Layout:
// The 3x3 matrix is RGB transform
// Last column: Gamma, OutGamma, 1.0 is BGR else 0.0
// Last row: all 0
// Last element: Gain

// #define VBA_COLD

// Based on GBC colors but with tweaked blue
const mat4 ATARI_LYNX_PROFILE = mat4(
  0.905, 0.10, 0.1575, 2.2,
  0.195, 0.65, 0.1425, 2.2,
 -0.10,  0.15, 0.80,   0.0,
  0.0,   0.0,  0.0,    0.91
);

const mat4 GAME_GEAR_PROFILE = ATARI_LYNX_PROFILE;

const mat4 GAME_BOY_COLOR_PROFILE = mat4(
  0.905, 0.10, 0.1575, 2.2,
  0.195, 0.65, 0.1425, 2.2,
 -0.10,  0.25, 0.70,   0.0,
  0.0,   0.0,  0.0,    0.91
);

const mat4 NEO_GEO_POCKET_COLOR_PROFILE = GAME_BOY_COLOR_PROFILE;
const mat4 WONDERSWAN_COLOR_PROFILE = GAME_BOY_COLOR_PROFILE;

const mat4 GAME_BOY_ADVANCE_PROFILE = mat4(
  0.905, 0.10, 0.1575, 2.2,
  0.195, 0.65, 0.1425, 2.2,
 -0.10,  0.25, 0.70,   1.0,
  0.0,   0.0,  0.0,    0.91
);

const mat4 GAME_BOY_ADVANCE_DARK_PROFILE = mat4(
#ifdef VBA_COLD
  0.68, 0.0825, 0.0825, 1.45 + 1.0,
  0.24, 0.6775, 0.24,   1.45,
  0.0,  0.24,   0.6775, 1.0,
  0.0,  0.0,    0.0,    1.0
#else
  0.73, 0.0825, 0.0825, 1.45 + 1.0,
  0.27, 0.6775, 0.24,   1.45,
  0.0,  0.24,   0.6775, 1.0,
  0.0,  0.0,    0.0,    1.0
#endif
);

const mat4 GAME_BOY_ADVANCE_AGS101_PROFILE = mat4(
  0.96, 0.0325,  0.001, 2.2,
  0.11, 0.89,   -0.03,  2.2,
 -0.07, 0.0775,  1.029, 1.0,
  0.0,  0.0,     0.0,   0.935
);

const mat4 NINTENDO_DS_PROFILE = mat4(
  0.835, 0.10,   0.105, 2.2,
  0.27,  0.6375, 0.175, 2.2,
 -0.105, 0.2625, 0.72,  0.0,
  0.0,   0.0,    0.0,   0.905
);

const mat4 NINTENDO_DS_LITE_PROFILE = mat4(
  0.93, 0.025, 0.008, 2.2,
  0.14, 0.90, -0.03,  2.2,
 -0.07, 0.075, 1.022, 1.0,
  0.0,  0.0,   0.0,   0.935
);

vec4 correct_color(vec4 rgba, mat4 profile) {
  // bring out our stored gamma and luminance
  float gamma     = profile[0].w;
  float out_gamma = profile[1].w;
  float lum       = profile[3].w;

  vec4 screen = pow(rgba, vec4(gamma)).rgba;

  screen = clamp(screen * lum, 0.0, 1.0);
  screen = profile * screen;

  return pow(screen, vec4(1.0 / out_gamma));
}