// Shader that replicates the LCD dynamics from a Game Boy Advance
// Author: hunterk, Pokefan531
// Source: https://github.com/libretro/slang-shaders/blob/master/handheld/shaders/color/gba-color.slang
// License: Public domain

#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

uniform bool u_correctColors;

#define TARGET_GAMMA 1.6
#define DISPLAY_GAMMA 2.2

vec4 correct_color(vec4 rgba) {
  float darken_intensity = 0.5;
  mat4 profile = mat4(
    0.80,  0.135, 0.195, 0.0, //red channel
    0.275, 0.64,  0.155, 0.0, //green channel
   -0.075, 0.30,  0.65,  0.0, //blue channel
    0.0,   0.0,   0.0,   0.93 //alpha
  );

  // bring out our stored luminance value
  float lum = profile[3].w;

  vec4 screen = pow(rgba, vec4(TARGET_GAMMA + darken_intensity)).rgba;

  screen = clamp(screen * lum, 0.0, 1.0);
  screen = profile * screen;

  return pow(screen, vec4(1.0 / DISPLAY_GAMMA));
}

vec4 hs_main() {
  if (u_correctColors)
    return correct_color(texture(u_source, v_texCoord));

  return texture(u_source, v_texCoord);
}

#endif