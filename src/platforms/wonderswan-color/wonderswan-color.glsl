// Author of the original color correction function: Pokefan531
// Source: https://pokefan531.tumblr.com/post/766008194709454848/handheld-lcd-shader-projects
// License: Public domain
// Reusing Game Boy Color variant here

#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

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

vec4 hs_main(vec2 uv) {
  vec4 color = texture(u_source, uv);

  if (u_correctColors)
    return ws_correct_color(color);

  return color;
}

#endif