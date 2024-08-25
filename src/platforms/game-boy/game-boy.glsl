// Author of the color correction function: hunterk, Pokefan531
// Source: https://github.com/libretro/glsl-shaders/blob/master/handheld/shaders/color/gbc-color.glsl
// Source: https://github.com/libretro/glsl-shaders/blob/master/handheld/shaders/color/gba-color.glsl
// License: Public domain

#ifdef VERTEX

void hs_main() {
}

#else // FRAGMENT

uniform bool u_recolor;
uniform bool u_correctColors;
uniform bool u_isGBA;
uniform vec3 u_palette[12];

#define gbc_lighten_intensity 1.0 /* 0 to 1 */
#define gba_darken_intensity 0.0 /* -0.25 to 1 */
#define target_gamma 2.2
#define display_gamma 2.2
#define sat 1.0
#define lum 0.94
#define contrast 1.0
#define blr 0.0
#define blg 0.0
#define blb 0.0
#define rr 0.82
#define gg 0.665
#define bb 0.73
#define rg 0.125
#define rb 0.195
#define gr 0.24
#define gb 0.075
#define br -0.06
#define bg 0.21
#define ar 0.3086
#define ag 0.6094
#define ab 0.0820

vec4 gbc_correct_color(vec4 rgba) {
  vec4 screen;

  if (u_isGBA)
    screen = pow(rgba, vec4(target_gamma - gba_darken_intensity)).rgba;
  else
    screen = pow(rgba, vec4(target_gamma - gbc_lighten_intensity)).rgba;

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

vec4 gb_apply_palette(vec4 rgba) {
  int r = int(rgba.r * 255.0);
  int g = int(rgba.g * 255.0);
  int b = int(rgba.b * 255.0);

  int layer, brightness;

  if (b > 0)
    layer = 0;
  else if (r > 0)
    layer = 1;
  else
    layer = 2;

  if (layer == 2)
    brightness = g;
  else
    brightness = r;

  if (brightness == 0xFF)
    return vec4(u_palette[layer * 4], 1);

  if (brightness == 0xC6)
    return vec4(u_palette[layer * 4 + 1], 1);

  if (brightness == 0x84)
    return vec4(u_palette[layer * 4 + 2], 1);

  if (brightness == 0x42)
    return vec4(u_palette[layer * 4 + 3], 1);

  return vec4(1, 0, 1, 1);
}

vec4 hs_main() {
  vec4 rgba = hs_texture(uv);

  if (u_recolor)
    rgba = gb_apply_palette(rgba);

  if (u_correctColors)
    rgba = gbc_correct_color(rgba);

  return rgba;
}

#endif