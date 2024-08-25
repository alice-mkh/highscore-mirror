// Shader that replicates the LCD dynamics from a GameBoy Advance
// Author: hunterk, Pokefan531
// Source: https://github.com/libretro/glsl-shaders/blob/master/handheld/shaders/color/gba-color.glsl (regular colors)
// Source: https://github.com/libretro/glsl-shaders/blob/master/handheld/shaders/color/vba-color.glsl (darker colors)
// License: Public domain

#ifdef VERTEX

void hs_main() {
}

#else // FRAGMENT

uniform bool u_correctColors;
uniform bool u_darkenColors;

#define sat 1.0
#define contrast 1.0
#define ar 0.3086
#define ag 0.6094
#define ab 0.0820

vec4 gba_correct_color(vec4 rgba) {
  mat4 color;
  float target_gamma, display_gamma, lum, darken_intensity;

  if (u_darkenColors) {
    darken_intensity = 1.7;
    target_gamma = 1.45;
    display_gamma = 1.45;
    lum = 1.0;
    color = mat4(
      0.73, 0.085, 0.085, 0.0, //red
      0.27, 0.675, 0.24,  0.0, //green
      0.0,  0.24,  0.675, 0.0, //blue
      0.0,  0.0,   0.0,   0.0  //alpha
    );
  } else {
    darken_intensity = 1.0;
    target_gamma = 2.2;
    display_gamma = 2.2;
    lum = 0.94;
    color = mat4(
      0.82, 0.125, 0.195, 0.0, //red
      0.24, 0.665, 0.075, 0.0, //green
     -0.06, 0.21,  0.73,  0.0, //blue
      0.0,  0.0,   0.0,   0.0  //alpha
    );
  }

  mat4 adjust = mat4(
    (1.0 - sat) * ar + sat, (1.0 - sat) * ar,       (1.0 - sat) * ar,       1.0,
    (1.0 - sat) * ag,       (1.0 - sat) * ag + sat, (1.0 - sat) * ag,       1.0,
    (1.0 - sat) * ab,       (1.0 - sat) * ab,       (1.0 - sat) * ab + sat, 1.0,
    0.0,                    0.0,                    0.0,                    1.0
  );

  vec4 avglum = vec4(0.5);

  color *= adjust;

  vec4 screen = pow(rgba, vec4(target_gamma + darken_intensity)).rgba;
  screen = mix(screen, avglum, (1.0 - contrast));
  screen = clamp(screen * lum, 0.0, 1.0);
  screen = color * screen;

  return pow(screen, vec4(1.0 / display_gamma));
}

vec4 hs_main() {
  if (u_correctColors)
    return gba_correct_color(hs_texture(uv));

  return hs_texture(uv);
}

#endif