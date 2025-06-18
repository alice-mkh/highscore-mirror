// Author of the original color correction function: Pokefan531
// Source: https://pokefan531.tumblr.com/post/766008194709454848/handheld-lcd-shader-projects
// License: Public domain
// Reusing Game Boy Color variant here

#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

uniform bool u_isColor;

#define MinInputLuminance 0.0
#define MaxInputLuminance 1.0
#define Gamma 0.8
#define OutputGamma 1.0
#define BackgroundColor vec3(0.43529411764705883, 0.5333333333333333, 0.41568627450980394)
#define ForegroundColor vec3(0.13333333333333333, 0.13725490196078433, 0.10588235294117647)

#define LIGHTEN_INTENSITY 0.0
#define TARGET_GAMMA 2.2
#define DISPLAY_GAMMA 2.2

vec4 ws_correct_color(vec4 rgba) {
  mat4 profile = mat4(
    0.905, 0.10, 0.1575, 0.0, //red channel
    0.195, 0.65, 0.1425, 0.0, //green channel
   -0.10,  0.25, 0.70,   0.0, //blue channel
    0.0,   0.0,  0.0,    0.91 //alpha channel
  );

  // bring out our stored luminance value
  float lum = profile[3].w;

  vec4 screen = pow(rgba, vec4(TARGET_GAMMA - LIGHTEN_INTENSITY)).rgba;

  screen = clamp(screen * lum, 0.0, 1.0);
  screen = profile * screen;

  return pow(screen, vec4(1.0 / DISPLAY_GAMMA));
}

vec4 apply_monochrome_colors(vec3 color) {
  float luminance = 0.299 * color.r + 0.587 * color.g + 0.114 * color.b;

  luminance = clamp(luminance, MinInputLuminance, MaxInputLuminance);
  luminance = (luminance - MinInputLuminance) / (MaxInputLuminance - MinInputLuminance);

  float opacity = 1.0 - luminance;
  opacity = pow(opacity, OutputGamma / Gamma);

  color = mix(BackgroundColor, ForegroundColor, opacity);

  return vec4(color, 1.0);
}

vec4 hs_main(vec2 uv) {
  vec4 color = texture(u_source, uv);

  if (u_correctColors) {
    if (u_isColor)
      return ws_correct_color(color);
    else
      return apply_monochrome_colors(color.rgb);
  }

  return color;
}

#endif