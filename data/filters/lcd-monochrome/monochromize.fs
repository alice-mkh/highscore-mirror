// Monochrome LCD shader
// Author: Alice Mikhaylenko
// This shader emulates a monochrome LCD screen
// License: GPL-3.0-or-later

// Converts input to monochrome and adjusts gamma to work on a monochrome LCD

// Input may be monochrome or colored, the shader will convert it to monochrome
// according to the NTSC luminance formula. You can specify the minimum and
// maximum luminance that everything will get mapped into. This can be useful
// when the input already has a palette applied to it that needs to be undone
// first.

#include "profile.inc"

vec4 hs_main() {
  const float gamma = PROFILE[0].w;
  const float minLuminance = PROFILE[2].x;
  const float maxLuminance = PROFILE[2].y;

  vec3 color = texture(u_source, v_texCoord).rgb;

  float luminance = dot(color, vec3(0.299, 0.587, 0.114));
  luminance = clamp(luminance, minLuminance, maxLuminance);
  luminance = (luminance - minLuminance) / (maxLuminance - minLuminance);

  float opacity = 1.0 - luminance;
  opacity = pow(opacity, 1.0 / gamma);

  return vec4(opacity, opacity, opacity, 1.0);
}