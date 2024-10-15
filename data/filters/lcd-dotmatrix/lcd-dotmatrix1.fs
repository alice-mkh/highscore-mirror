_IN_ vec2 integerSize;
_IN_ vec2 pixelSize;
_IN_ float viewportPixelSize;

uniform float MinInputLuminance;
uniform float MaxInputLuminance;
uniform float Gamma;
uniform float GridStrength;

#define FULL_SIZE 4.0

float calculatePixelOpacity(vec2 pos) {
  vec2 pixelCenter = floor(pos) + vec2(0.5) - 1.0;

  vec3 color = hs_texture(pixelCenter / integerSize).rgb;

  float luminance = 0.3 * color.r + 0.59 * color.g + 0.11 * color.b;

  luminance = (luminance - MinInputLuminance) / (MaxInputLuminance - MinInputLuminance);

  // Game Boy pixels are dark rather than light
  float opacity = 1.0 - luminance;
  opacity = pow(opacity, 1.0 / Gamma);

  return opacity;
}

vec4 hs_main() {
  vec2 pos = uv * integerSize;
  vec2 posWithinPixel = mod(uv * integerSize, pixelSize);

  float pixelOpacity = calculatePixelOpacity(pos);
  float gridOpacity = 0.0;

  if (floor(posWithinPixel.x) < 0.5 || floor(posWithinPixel.y) < 0.5) {
    float gridMultiplier = min(viewportPixelSize / FULL_SIZE, 1.0);

    gridOpacity = mix(0.0, GridStrength, gridMultiplier);
  }

  float totalOpacity = pixelOpacity * (1.0 - gridOpacity);

  return vec4(pixelOpacity, gridOpacity, totalOpacity, 0.0);
}