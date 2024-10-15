_IN_ vec2 integerSize;

uniform vec3 BackgroundColor;
uniform vec3 LightForegroundColor;
uniform vec3 DarkForegroundColor;

vec4 hs_main() {
  float pixelOpacity = hs_texture(uv / u_outputSize * integerSize).r;
  float gridOpacity = hs_texture(uv / u_outputSize * integerSize).g;

  vec3 pixelColor = mix(LightForegroundColor, DarkForegroundColor, pixelOpacity);
  vec3 color = mix(pixelColor, BackgroundColor, gridOpacity);

  return vec4(color, 1.0);
}