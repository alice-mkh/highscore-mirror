uniform int Mode;

#define MODE_GENERIC 0
#define MODE_ATARI_LYNX 1
#define MODE_GAME_GEAR 2
#define MODE_GBC 3
#define MODE_GBA_ORIGINAL 4
#define MODE_GBA_DARK 5
#define MODE_GBA_AGS101 6
#define MODE_DS 7
#define MODE_DS_LITE 8
#define MODE_NGPC 9
#define MODE_WS_COLOR 10

// #define VBA_COLD

out float gamma;
out float outGamma;
out float gain;
out float bgr;
out mat3 colorMatrix;

// Color correction matrices are by Pokefan531
// Source: https://pokefan531.tumblr.com/post/766008194709454848/handheld-lcd-shader-projects
// License: Public domain

mat4 getProfile() {
  // Layout:
  // The 3x3 matrix is RGB transform
  // Last column: Gamma, OutGamma, 1.0 is BGR else 0.0
  // Last row: all 0
  // Last element: Gain

  if (Mode == MODE_GENERIC) {
    return mat4(
      0.75, 0.0,  0.0,  2.2,
      0.0,  0.75, 0.0,  2.2,
      0.0,  0.0,  0.75, 0.0,
      0.0,  0.0,  0.0,  1.5
    );
  }

  if (Mode == MODE_ATARI_LYNX || Mode == MODE_GAME_GEAR) {
    return mat4(
      0.905, 0.10, 0.1575, 2.2,
      0.195, 0.65, 0.1425, 2.2,
     -0.10,  0.15, 0.80,   0.0,
      0.0,   0.0,  0.0,    0.91
    );
  }

  if (Mode == MODE_GBC || Mode == MODE_WS_COLOR) {
    return mat4(
      0.905, 0.10, 0.1575, 2.2,
      0.195, 0.65, 0.1425, 2.2,
     -0.10,  0.25, 0.70,   0.0,
      0.0,   0.0,  0.0,    0.91
    );
  }

  if (Mode == MODE_GBA_ORIGINAL) {
    return mat4(
      0.905, 0.10, 0.1575, 2.2,
      0.195, 0.65, 0.1425, 2.2,
     -0.10,  0.25, 0.70,   1.0,
      0.0,   0.0,  0.0,    0.91
    );
  }

  if (Mode == MODE_GBA_DARK) {
#ifdef VBA_COLD
    profile = mat4(
      0.68, 0.0825, 0.0825, 1.45 + 1.0,
      0.24, 0.6775, 0.24,   1.45,
      0.0,  0.24,   0.6775, 1.0,
      0.0,  0.0,    0.0,    1.0
    );
#else
    return mat4(
      0.73, 0.0825, 0.0825, 1.45 + 1.0,
      0.27, 0.6775, 0.24,   1.45,
      0.0,  0.24,   0.6775, 1.0,
      0.0,  0.0,    0.0,    1.0
    );
#endif
  }

  if (Mode == MODE_GBA_AGS101) {
    return mat4(
      0.96, 0.0325,  0.001, 2.2,
      0.11, 0.89,   -0.03,  2.2,
     -0.07, 0.0775,  1.029, 1.0,
      0.0,  0.0,     0.0,   0.935
    );
  }

  if (Mode == MODE_DS) {
    return mat4(
      0.835, 0.10,   0.105, 2.2,
      0.27,  0.6375, 0.175, 2.2,
     -0.105, 0.2625, 0.72,  0.0,
      0.0,   0.0,    0.0,   0.905
    );
  }

  if (Mode == MODE_DS_LITE) {
    return mat4(
      0.93, 0.025, 0.008, 2.2,
      0.14, 0.90, -0.03,  2.2,
     -0.07, 0.075, 1.022, 1.0,
      0.0,  0.0,   0.0,   0.935
    );
  }

  if (Mode == MODE_NGPC) {
    return mat4(
      0.905, 0.10, 0.1575, 2.2,
      0.195, 0.65, 0.1425, 2.2,
     -0.10,  0.30, 0.65,   1.0,
      0.0,   0.0,  0.0,    0.91
    );
  }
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