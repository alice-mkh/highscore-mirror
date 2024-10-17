// Dotmatrix shader
// Author: Alice Mikhaylenko
// This shader emulates a monochrome LCD screen
// License: GPL-3.0-or-later

// Take the image from the first pass and upscale it to the actual size.
// The line separators will get slightly smeared in process.
// Pixels will get interpolated between DarkForegroundColor (opacity 1) and
// LightForegroundColor (opacity 0), while BackgroundColor will be used for the
// grid lines

in vec2 integerSize;

uniform vec3 BackgroundColor;
uniform vec3 LightForegroundColor;
uniform vec3 DarkForegroundColor;

vec4 hs_main() {
  // Not a color, red and green channel are opacities
  vec4 inputData = texture(u_source, v_texCoord * u_outputSize.zw * integerSize);

  float pixelOpacity = inputData.r;
  float gridOpacity = inputData.g;

  vec3 pixelColor = mix(LightForegroundColor, DarkForegroundColor, pixelOpacity);
  vec3 color = mix(pixelColor, BackgroundColor, gridOpacity);

  return vec4(color, 1.0);
}