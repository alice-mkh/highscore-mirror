// Author of the color correction function: Pokefan531
// Source: https://pokefan531.tumblr.com/post/766008194709454848/handheld-lcd-shader-projects
// License: Public domain

#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

uniform bool u_isGBA;
uniform int u_gbaColorCorrectionMode;

#define COLOR_CORRECTION_AGS101   0
#define COLOR_CORRECTION_ORIGINAL 1
#define COLOR_CORRECTION_DARK     2

#define WHITE_BALANCE

vec4 gba_correct_color(vec4 rgba) {
  float darken_intensity, target_gamma, display_gamma;
  mat4 profile;

  if (u_gbaColorCorrectionMode == COLOR_CORRECTION_ORIGINAL) {
    darken_intensity = 0.0;
    target_gamma = 2.2;
    display_gamma = 2.2;
    profile = mat4(
      0.905, 0.10, 0.1575, 0.0, //red channel
      0.195, 0.65, 0.1425, 0.0, //green channel
     -0.10,  0.25, 0.70,   0.0, //blue channel
      0.0,   0.0,  0.0,    0.91 //alpha channel
    );
  } else if (u_gbaColorCorrectionMode == COLOR_CORRECTION_DARK) {
    darken_intensity = 1.0;
    target_gamma = 1.45;
    display_gamma = 1.45;
#ifdef VBA_COLD
    profile = mat4(
      0.68, 0.0825, 0.0825, 0.0, //red channel
      0.24, 0.6775, 0.24,   0.0, //green channel
      0.0,  0.24,   0.6775, 0.0, //blue channel
      0.0,  0.0,    0.0,    1.0  //alpha
    );
#else
    profile = mat4(
      0.73, 0.0825, 0.0825, 0.0, //red channel
      0.27, 0.6775, 0.24,   0.0, //green channel
      0.0,  0.24,   0.6775, 0.0, //blue channel
      0.0,  0.0,    0.0,    1.0  //alpha
    );
#endif
  } else if (u_gbaColorCorrectionMode == COLOR_CORRECTION_AGS101) {
    darken_intensity = 0.0;
    target_gamma = 2.2;
    display_gamma = 2.2;
    profile = mat4(
      0.96, 0.0325,  0.001, 0.0,  //red channel
      0.11, 0.89,   -0.03,  0.0,  //green channel
     -0.07, 0.0775,  1.029, 0.0,  //blue channel
      0.0,  0.0,     0.0,   0.935 //alpha channel
    );
  }

  // bring out our stored luminance value
  float lum = profile[3].w;

  vec4 screen = pow(rgba, vec4(target_gamma + darken_intensity)).rgba;

  screen = clamp(screen * lum, 0.0, 1.0);
  screen = profile * screen;

  return pow(screen, vec4(1.0 / display_gamma));
}

vec4 gbc_correct_color(vec4 rgba) {
  float lighten_intensity = 0.0;
  float target_gamma = 2.2;
  float display_gamma = 2.2;
  mat4 profile = mat4(
    0.905, 0.10, 0.1575, 0.0, //red channel
    0.195, 0.65, 0.1425, 0.0, //green channel
   -0.10,  0.25, 0.70,   0.0, //blue channel
    0.0,   0.0,  0.0,    0.91 //alpha channel
  );

  // bring out our stored luminance value
  float lum = profile[3].w;

  vec4 screen = pow(rgba, vec4(target_gamma - lighten_intensity)).rgba;

  screen = clamp(screen * lum, 0.0, 1.0);
  screen = profile * screen;

  return pow(screen, vec4(1.0 / display_gamma));
}

vec4 hs_main(vec2 uv) {
  vec4 rgba = texture(u_source, uv);

  if (u_correctColors) {
    if (u_isGBA)
      rgba = gba_correct_color(rgba);
    else
      rgba = gbc_correct_color(rgba);
  }

  return rgba;
}

#endif