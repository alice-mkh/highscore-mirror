uniform float Noise;

// Copied from https://stackoverflow.com/a/4275343
float rand(vec2 uv) {
  return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453) * 2.0 - 1.0;
}

float getRFNoise(vec2 uv) {
  float noiseLevel = mix(0.025, 0.075, Noise);

  uv *= (1.0 + u_volume * 2.5 * Noise);

  return noiseLevel * rand(uv * float(u_phase + 1000));
}