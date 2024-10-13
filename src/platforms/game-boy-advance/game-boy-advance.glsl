// Shader that replicates the LCD dynamics from a GameBoy Advance
// Author: hunterk, Pokefan531
// Source: https://github.com/libretro/slang-shaders/blob/master/handheld/shaders/color/gba-color.slang (regular colors)
// Source: https://github.com/libretro/slang-shaders/blob/master/handheld/shaders/color/vba-color.slang (darker colors)
// License: Public domain

#ifdef VERTEX

void hs_main() {
}

#else // FRAGMENT

uniform bool u_correctColors;
uniform bool u_darkenColors;

vec4 gba_correct_color(vec4 rgba) {
  float target_gamma, display_gamma, darken_intensity;
  mat4 profile;

  if (u_darkenColors) {
    darken_intensity = 1.7;
    target_gamma = 1.45;
    display_gamma = 1.45;
    profile = mat4(
      0.73, 0.085, 0.085, 0.0, //red channel
      0.27, 0.675, 0.24,  0.0, //green channel
      0.0,  0.24,  0.675, 0.0, //blue channel
      0.0,  0.0,   0.0,   1.0  //alpha
    );
  } else {
    darken_intensity = 0.5;
    target_gamma = 2.0;
    display_gamma = 2.0;
    profile = mat4(
      0.80,  0.135, 0.195, 0.0, //red channel
      0.275, 0.64,  0.155, 0.0, //green channel
     -0.075, 0.225, 0.65,  0.0, //blue channel
      0.0,   0.0,   0.0,   0.93 //alpha
    );
  }

  // bring out our stored luminance value
  float lum = profile[3].w;

  vec4 screen = pow(rgba, vec4(target_gamma + darken_intensity)).rgba;

  screen = clamp(screen * lum, 0.0, 1.0);
  screen = profile * screen;

  return pow(screen, vec4(1.0 / display_gamma));
}

vec4 hs_main() {
  if (u_correctColors)
    return gba_correct_color(hs_texture(uv));

  return hs_texture(uv);
}

#endif