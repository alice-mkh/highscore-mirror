// Dotmatrix shader
// Author: Alice Mikhaylenko
// This shader emulates a monochrome LCD screen
// License: GPL-3.0-or-later

// The first pass returns an intermediate image, integer scaled and with
// R and G channels representing opacity of the current pixel and the grid line
// intensity respectively

in vec2 integerSize;
in vec2 pixelSize;
in float scaleFactor;

// Input may be monochrome or colored, the shader will convert it to monochrome
// according to the NTSC luminance formula. You can specify the minimum and
// maximum luminance that everything will get mapped into. This can be useful
// when the input already has a palette applied to it that needs to be undone
// first.
uniform float MinInputLuminance;
uniform float MaxInputLuminance;

uniform float Gamma;
uniform float GridStrength;

#define FULL_SIZE 4.0

float calculatePixelOpacity(vec2 pos) {
  vec2 pixelCenter = floor(pos) + vec2(0.5) - 1.0;

  vec3 color = texture(u_source, pixelCenter / integerSize).rgb;

  float luminance = 0.299 * color.r + 0.587 * color.g + 0.114 * color.b;

  luminance = clamp(luminance, MinInputLuminance, MaxInputLuminance);
  luminance = (luminance - MinInputLuminance) / (MaxInputLuminance - MinInputLuminance);

  float opacity = 1.0 - luminance;
  opacity = pow(opacity, 1.0 / Gamma);

  return opacity;
}

vec4 hs_main() {
  vec2 pos = v_texCoord * integerSize;
  vec2 posWithinPixel = mod(v_texCoord * integerSize, pixelSize);

  float pixelOpacity = calculatePixelOpacity(pos);
  float gridOpacity = 0.0;

  if (floor(posWithinPixel.x) < 0.5 || floor(posWithinPixel.y) < 0.5) {
    // When the output is small the lines will get thicker; compensate for that
    float gridMultiplier = min(scaleFactor / FULL_SIZE, 1.0);

    gridOpacity = mix(0.0, GridStrength, gridMultiplier);
  }

  return vec4(pixelOpacity, gridOpacity, 0.0, 0.0);
}