uniform float Noise;

// Copied from https://stackoverflow.com/a/4275343
float rand(vec2 uv) {
  return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453) * 2.0 - 1.0;
}

float getRFNoise(vec2 uv) {
  float noiseLevel = mix(0.025, 0.08, Noise * 0.5);

  if (Noise > 1.0) {
    float volumeFloor = 2.0 - Noise;
    float interference = max(0.0, (u_volume * u_volume - volumeFloor)) / (1.0 - volumeFloor);

    interference *= 0.125;

    uv *= (1.0 + sin(interference * 2.0 * PI) * 100.0);
  }

  return noiseLevel * rand(uv * float(u_phase + 1000));
}