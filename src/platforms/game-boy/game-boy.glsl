// Author of the color correction function: hunterk, Pokefan531
// Source: https://github.com/libretro/slang-shaders/blob/master/handheld/shaders/color/gbc-color.slang
// Source: https://github.com/libretro/slang-shaders/blob/master/handheld/shaders/color/gba-color.slang
// License: Public domain

#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

uniform bool u_isMonochrome;
uniform bool u_usePalette;
uniform int u_colorCorrectionMode;
uniform bool u_isGBC;
uniform bool u_isGBA;
uniform vec3 u_palette[12];

#define COLOR_CORRECTION_DMG    0
#define COLOR_CORRECTION_POCKET 1
#define COLOR_CORRECTION_LIGHT  2

#define gbc_lighten_intensity 0.5 /* 0 to 1 */
#define gba_darken_intensity 0.5 /* -0.25 to 1 */
#define target_gamma_gbc 2.2
#define display_gamma_gbc 2.2
#define target_gamma_gba 2.0
#define display_gamma_gba 2.0
#define display_gamma_mono 1.6

vec4 apply_monochrome_colors(vec4 rgba) {
  vec3 bg_color, fg_color;
  float min_opacity;

  if (u_colorCorrectionMode == COLOR_CORRECTION_DMG) {
    bg_color = vec3(0.547058824, 0.605882353, 0.031372549);
    fg_color = vec3(0.160784314, 0.254901961, 0.223529412);
    min_opacity = 0.25;
  } else if (u_colorCorrectionMode == COLOR_CORRECTION_POCKET) {
    bg_color = vec3(0.43137254901960786, 0.5529411764705883, 0.44313725490196076);
    fg_color = vec3(0.09019607843137255, 0.1568627450980392, 0.07450980392156863);
    min_opacity = 0.0;
  } else if (u_colorCorrectionMode == COLOR_CORRECTION_LIGHT) {
    bg_color = vec3(0.0, 0.8862745098039215, 0.9607843137254902);
    fg_color = vec3(0.0, 0.5372549019607843, 0.48627450980392156);
    min_opacity = 0.1;
  }

  float luminance = 0.299 * rgba.r + 0.587 * rgba.g + 0.114 * rgba.b;
  luminance = clamp(luminance, 0.0, 1.0);

  float opacity = 1.0 - luminance;
  opacity = pow(opacity, 1.0 / display_gamma_mono);
  opacity = mix(min_opacity, 1.0, opacity);

  vec3 color = mix(bg_color, fg_color, opacity);

  return vec4(color, 1.0);
}

vec4 gbc_correct_color(vec4 rgba) {
  mat4 profile = mat4(
      0.80,  0.135, 0.195, 0.0, //red
      0.275, 0.64,  0.155, 0.0, //green
     -0.075, 0.225, 0.65,  0.0, //blue
      0.0,   0.0,   0.0,   0.93 //alpha
  );

  // bring out our stored luminance value
  float lum = profile[3].w;

  float display_gamma;
  vec4 screen;

  if (u_isGBA) {
    screen = pow(rgba, vec4(target_gamma_gba + gba_darken_intensity)).rgba;
    display_gamma = display_gamma_gba;
  } else {
    screen = pow(rgba, vec4(target_gamma_gbc - gbc_lighten_intensity)).rgba;
    display_gamma = display_gamma_gbc;
  }

  screen = clamp(screen * lum, 0.0, 1.0);
  screen = profile * screen;

  return pow(screen, vec4(1.0 / display_gamma));
}

vec4 gb_apply_palette(vec4 rgba) {
  int r = int(rgba.r * 255.0);
  int g = int(rgba.g * 255.0);
  int b = int(rgba.b * 255.0);

  int layer, brightness, offset;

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
    offset = 0;
  else if (brightness == 0xC6)
    offset = 1;
  else if (brightness == 0x84)
    offset = 2;
  else if (brightness == 0x42)
    offset = 3;
  else
    return vec4(1, 0, 1, 1);

  return vec4(u_palette[layer * 4 + offset], 1);
}

vec4 hs_main(vec2 uv) {
  vec4 rgba = texture(u_source, uv);

  if (u_isMonochrome)
    rgba = gb_apply_palette(rgba);

  if (u_correctColors) {
    if (u_isMonochrome && !u_usePalette)
      rgba = apply_monochrome_colors(rgba);
    else if (u_isGBC || u_isGBA)
      rgba = gbc_correct_color(rgba);
  }

  return rgba;
}

#endif