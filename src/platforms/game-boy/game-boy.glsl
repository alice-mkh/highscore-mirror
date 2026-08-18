#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

uniform int u_colorCorrectionMode;

#define COLOR_CORRECTION_DMG    0
#define COLOR_CORRECTION_POCKET 1
#define COLOR_CORRECTION_LIGHT  2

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

vec4 hs_main(vec2 uv) {
  vec4 rgba = hs_texture(u_source, uv);

  if (u_correctColors)
    rgba = apply_monochrome_colors(rgba);

  return rgba;
}

#endif