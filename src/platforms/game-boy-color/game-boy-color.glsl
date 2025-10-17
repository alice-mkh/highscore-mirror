// Author of the color correction function: Pokefan531
// Source: https://pokefan531.tumblr.com/post/766008194709454848/handheld-lcd-shader-projects
// License: Public domain

#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

uniform bool u_isGBA;

#define gbc_lighten_intensity 0.0
#define gba_darken_intensity 0.0
#define target_gamma 2.2
#define display_gamma 2.2

vec4 gbc_correct_color(vec4 rgba) {
  mat4 profile = mat4(
    0.905, 0.10, 0.1575, 0.0, //red channel
    0.195, 0.65, 0.1425, 0.0, //green channel
   -0.10,  0.25, 0.70,   0.0, //blue channel
    0.0,   0.0,  0.0,    0.91 //alpha channel
  );

  // bring out our stored luminance value
  float lum = profile[3].w;

  vec4 screen;

  if (u_isGBA)
    screen = pow(rgba, vec4(target_gamma + gba_darken_intensity)).rgba;
  else
    screen = pow(rgba, vec4(target_gamma - gbc_lighten_intensity)).rgba;

  screen = clamp(screen * lum, 0.0, 1.0);
  screen = profile * screen;

  return pow(screen, vec4(1.0 / display_gamma));
}

vec4 hs_main(vec2 uv) {
  vec4 rgba = texture(u_source, uv);

  if (u_correctColors)
    rgba = gbc_correct_color(rgba);

  return rgba;
}

#endif