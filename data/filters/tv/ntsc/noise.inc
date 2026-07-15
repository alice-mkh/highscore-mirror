uniform float Noise;

// Copied from https://stackoverflow.com/a/4275343
float rand(vec2 uv) {
  return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453) * 2.0 - 1.0;
}

float getRFNoise(vec2 uv) {
  float noiseLevel = mix(0.025, 0.08, Noise * Noise * 0.5);

  if (abs(u_volume) > 0.0)
    uv.x *= (0.004 + abs(u_volume) * 0.001);

  return noiseLevel * rand(uv + vec2(0.0, 1.0 + float(u_phase) * 0.1));
}