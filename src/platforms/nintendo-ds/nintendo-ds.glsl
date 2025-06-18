// Author of the color correction function: Pokefan531
// Source: https://github.com/libretro/slang-shaders/blob/master/handheld/shaders/color/nds-color.slang (DS Phat)
// Source: https://github.com/libretro/slang-shaders/blob/master/handheld/shaders/color/sp101-color.slang (DS Lite)
// License: Public domain

#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

uniform int u_colorCorrectionMode;

#define COLOR_CORRECTION_DS_LITE  0
#define COLOR_CORRECTION_ORIGINAL 1

#define target_gamma 2.2
#define display_gamma 2.2

vec4 ds_correct_color(vec4 rgba) {
  mat4 profile;

  if (u_colorCorrectionMode == COLOR_CORRECTION_ORIGINAL) {
    profile = mat4(
      0.835, 0.10,   0.105, 0.0,  //red channel
      0.27,  0.6375, 0.175, 0.0,  //green channel
     -0.105, 0.2625, 0.72,  0.0,  //blue channel
      0.0,   0.0,    0.0,   0.905 //alpha channel
    );
  } else if (u_colorCorrectionMode == COLOR_CORRECTION_DS_LITE) {
    profile = mat4(
      0.93, 0.025, 0.008, 0.0,  //red channel
      0.14, 0.90, -0.03,  0.0,  //green channel
     -0.07, 0.075, 1.022, 0.0,  //blue channel
      0.0,  0.0,   0.0,   0.935 //alpha channel
    );
  }

  // bring out our stored luminance value
  float lum = profile[3].w;

  // our adjustments need to happen in linear gamma
  vec4 screen = pow(rgba, vec4(target_gamma)).rgba;

  screen = clamp(screen * lum, 0.0, 1.0);
  screen = profile * screen;

  return pow(screen, vec4(1.0 / display_gamma));
}

vec4 hs_main(vec2 uv) {
  vec4 color = texture(u_source, uv);

  if (u_correctColors)
    return ds_correct_color(color);

  return color;
}

#endif