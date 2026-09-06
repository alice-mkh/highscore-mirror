uniform float Noise;

// Copied from https://stackoverflow.com/a/4275343
float rand(vec2 uv) {
  return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453) * 2.0 - 1.0;
}

float getRFNoise(vec2 uv) {
  float noiseLevel = mix(0.0, 0.03, Noise * Noise);

  float waves = sin((uv.x + float(u_phase) * 0.4) * 201.0 * PI + uv.y * 100.0) * 0.5;
  float noise = rand(uv + vec2(0.0, 1.0 + float(u_phase) * 0.1));

  float audioLevel = clamp(abs(u_audioLevel), 0.0, 1.0);

  return noiseLevel * (noise - waves * audioLevel);
}