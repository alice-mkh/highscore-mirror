// Shader that replicates the LCD dynamics from a GameBoy Advance
// Author: hunterk, Pokefan531
// Source: https://github.com/libretro/glsl-shaders/blob/master/handheld/shaders/color/nds-color.glsl
// License: Public domain

#ifdef VERTEX

void hs_main() {
}

#else // FRAGMENT

uniform bool u_correctColors;

#define target_gamma 1.91
#define display_gamma 1.91
#define sat 1.0
#define lum 0.89
#define contrast 1.0
#define blr 0.0
#define blg 0.0
#define blb 0.0
#define rr 0.87
#define gg 0.645
#define bb 0.73
#define rg 0.10
#define rb 0.10
#define gr 0.255
#define gb 0.17
#define br -0.125
#define bg 0.255
#define ar 0.3086
#define ag 0.6094
#define ab 0.0820

vec4 ds_correct_color(vec4 rgba) {
  vec4 screen = pow(rgba, vec4(target_gamma)).rgba;
  vec4 avglum = vec4(0.5);
  screen = mix(screen, avglum, (1.0 - contrast));

  mat4 color = mat4(
    rr,  rg,  rb,  0.0, //red
    gr,  gg,  gb,  0.0, //green
    br,  bg,  bb,  0.0, //blue
    blr, blg, blb, 0.0  //alpha
  );

  mat4 adjust = mat4(
    (1.0 - sat) * ar + sat, (1.0 - sat) * ar,       (1.0 - sat) * ar,       1.0,
    (1.0 - sat) * ag,       (1.0 - sat) * ag + sat, (1.0 - sat) * ag,       1.0,
    (1.0 - sat) * ab,       (1.0 - sat) * ab,       (1.0 - sat) * ab + sat, 1.0,
    0.0,                    0.0,                    0.0,                    1.0
  );

  color *= adjust;
  screen = clamp(screen * lum, 0.0, 1.0);
  screen = color * screen;

  return pow(screen, vec4(1.0 / display_gamma));
}

vec4 hs_main() {
  if (u_correctColors)
    return ds_correct_color(hs_texture(uv));

  return hs_texture(uv);
}

#endif