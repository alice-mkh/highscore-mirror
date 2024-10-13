// Shader that replicates the LCD dynamics from a GameBoy Advance
// Author: hunterk, Pokefan531
// Source: https://github.com/libretro/slang-shaders/blob/master/handheld/shaders/color/nds-color.slang
// License: Public domain

#ifdef VERTEX

void hs_main() {
}

#else // FRAGMENT

uniform bool u_correctColors;

#define WHITE_BALANCE

#define target_gamma 2.0
#define display_gamma 2.0

vec4 ds_correct_color(vec4 rgba) {
#ifdef WHITE_BALANCE
  mat4 profile = mat4(
     0.815, 0.10, 0.1075, 0.0,  //red channel
     0.275, 0.64, 0.1725, 0.0,  //green channel
    -0.09,  0.26, 0.72,   0.0,  //blue channel
     0.0,   0.0,   0.0,   0.915 //alpha
  );
#else
  mat4 profile = mat4(
     0.705, 0.09,  0.1075, 0.0, //red channel
     0.235, 0.585, 0.1725, 0.0, //green channel
    -0.075, 0.24,  0.72,   0.0, //blue channel
     0.0,   0.0,   0.0,    1.0  //alpha
  );
#endif

  // bring out our stored luminance value
  float lum = profile[3].w;

  // our adjustments need to happen in linear gamma
  vec4 screen = pow(rgba, vec4(target_gamma)).rgba;

  screen = clamp(screen * lum, 0.0, 1.0);
  screen = profile * screen;

  return pow(screen, vec4(1.0 / display_gamma));
}

vec4 hs_main() {
  if (u_correctColors)
    return ds_correct_color(hs_texture(uv));

  return hs_texture(uv);
}

#endif