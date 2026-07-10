#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

#define MinInputLuminance 0.066666667
#define MaxInputLuminance 1.0
#define BackgroundColor vec3(0.16470588235294117, 0.16470588235294117, 0.14901960784313725)
#define ForegroundColor vec3(0.5333333333333333, 0.596078431372549, 0.5372549019607843)

vec4 apply_monochrome_colors (vec3 color) {
  float luminance = 0.299 * color.r + 0.587 * color.g + 0.114 * color.b;

  luminance = clamp(luminance, MinInputLuminance, MaxInputLuminance);
  luminance = (luminance - MinInputLuminance) / (MaxInputLuminance - MinInputLuminance);

  color = mix(BackgroundColor, ForegroundColor, luminance);

  return vec4(color, 1.0);
}

vec4 hs_main(vec2 uv) {
  vec4 color = hs_texture(u_source, uv);

  if (u_correctColors)
    return apply_monochrome_colors(color.rgb);

  return color;
}

#endif