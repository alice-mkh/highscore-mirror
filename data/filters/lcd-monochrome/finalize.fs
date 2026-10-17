// Monochrome LCD shader
// Author: Alice Mikhaylenko
// This shader emulates a monochrome LCD screen
// License: GPL-3.0-or-later

// Takes the image with the grid and upscales it to the actual size, replaces
// the transient colors with the final ones and adds a shadow

in vec2 integerSize;

#include "profile.inc"

#define SHADOW_OFFSET vec2(0.0, 1.0)
#define SHADOW_STRENGTH 0.4

#if PLATFORM == PLATFORM_GAME_BOY || PLATFORM ==  PLATFORM_GAME_BOY_POCKET
#define OUTPUT_GAMMA 2.2
#else
#define OUTPUT_GAMMA 1.0
#endif

vec4 hs_main() {
  const vec3 bgColor = PROFILE[0].xyz;
  const vec3 fgColor = PROFILE[1].xyz;
  const float minOpacity = PROFILE[2].z;
  const float gridStrength = PROFILE[3].x;

  // Not a color, red and green channel are opacities
  vec4 inputData = texture(u_passOutputGrid, v_texCoord * u_outputSize.zw * integerSize);

  float pixelOpacity = min(inputData.r, 1.0);
  pixelOpacity = pow(pixelOpacity, OUTPUT_GAMMA);
  pixelOpacity = mix(minOpacity, 1.0, pixelOpacity);

  float gridOpacity;
  if (u_blurred)
    gridOpacity = 0.0;
  else
    gridOpacity = inputData.g * gridStrength;

  vec3 color = bgColor;
#if PLATFORM != PLATFORM_GAME_BOY_LIGHT
  vec2 shadowOffset = mat2(
    cos(u_rotationAngle), -sin(u_rotationAngle),
    sin(u_rotationAngle),  cos(u_rotationAngle)
  ) * SHADOW_OFFSET;

  float shadowOpacity = texture(
    u_passOutputShadow, v_texCoord - shadowOffset * u_passOutputShadowSize.zw
  ).r * SHADOW_STRENGTH;
  color = mix(color, vec3(0.0), shadowOpacity);
#endif

#if PLATFORM == PLATFORM_NEO_GEO_POCKET
  color = mix(color, fgColor, mix(gridOpacity, 1.0, pixelOpacity));
#else
  color = mix(color, fgColor, mix(0.0, 1.0 - gridOpacity, pixelOpacity));
#endif

  return vec4(color, 1.0);
}