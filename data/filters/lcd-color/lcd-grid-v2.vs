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

out float gamma;
out float outGamma;
out float gain;
out float bgr;
out mat3 colorMatrix;

// Color correction matrices are by hunterk, Pokefan531
// Sources:
// - https://github.com/libretro/slang-shaders/blob/master/handheld/shaders/color/gbc-color.slang (GBC)
// - https://github.com/libretro/slang-shaders/blob/master/handheld/shaders/color/gba-color.slang (GBA)
// - https://github.com/libretro/slang-shaders/blob/master/handheld/shaders/color/sp101-color.slang (AGS101)
// - https://github.com/libretro/slang-shaders/blob/master/handheld/shaders/color/nds-color.slang (DS Phat)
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
      0.80,  0.135, 0.195, 1.6 + 0.5,
      0.275, 0.64,  0.155, 2.0,
     -0.075, 0.125, 0.75,  0.0,
      0.0,   0.0,   0.0,   0.93
    );
  }

  if (Mode == MODE_GBC) {
    return mat4(
      0.80,  0.135, 0.195, 2.2 - 0.5,
      0.275, 0.64,  0.155, 2.2,
     -0.075, 0.225, 0.65,  0.0,
      0.0,   0.0,   0.0,   0.93
    );
  }

  if (Mode == MODE_GBA_ORIGINAL) {
    return mat4(
      0.80,  0.135, 0.195, 2.0 + 0.5,
      0.275, 0.64,  0.155, 2.0,
     -0.075, 0.225, 0.65,  1.0,
      0.0,   0.0,   0.0,   0.93
    );
  }

  if (Mode == MODE_GBA_DARK) {
    return mat4(
      0.73, 0.085, 0.085, 1.45 + 1.7,
      0.27, 0.675, 0.24,  1.45,
      0.0,  0.24,  0.675, 1.0,
      0.0,  0.0,   0.0,   1.0
    );
  }

  if (Mode == MODE_DS) {
    return mat4(
      0.815, 0.10, 0.1075, 2.0,
      0.275, 0.64, 0.1725, 2.0,
     -0.09,  0.26, 0.72,   0.0,
      0.0,   0.0,   0.0,   0.915
    );
  }

  if (Mode == MODE_GBA_AGS101 || Mode == MODE_DS_LITE) {
    return mat4(
      0.955, 0.0375,  0.0025, 2.0,
      0.11,  0.885,  -0.03,   2.0,
     -0.065, 0.0775,  1.0275, 0.0,
      0.0,   0.0,     0.0,    0.94
    );
  }

  if (Mode == MODE_NGPC) {
    return mat4(
      0.80,  0.135, 0.195, 2.2 + 0.5,
      0.275, 0.64,  0.155, 2.2,
     -0.075, 0.30,  0.65,  0.0,
      0.0,   0.0,   0.0,   0.93
    );
  }

  if (Mode == MODE_WS_COLOR) {
    return mat4(
      0.80,  0.135, 0.195, 2.2,
      0.275, 0.64,  0.155, 2.2,
     -0.075, 0.225, 0.65,  0.0,
      0.0,   0.0,   0.0,   0.93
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