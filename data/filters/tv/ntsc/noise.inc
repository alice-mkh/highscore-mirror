uniform float Noise;

// Copied from https://stackoverflow.com/a/4275343
float rand(vec2 uv) {
  return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453) * 2.0 - 1.0;
}

float getRFNoise(vec2 uv) {
  float noiseLevel = mix(0.025, 0.08, Noise * 0.5);

  if (Noise > 1.0) {
    float volumeFloor = 2.0 - Noise;
    float interference = (u_volume * u_volume - volumeFloor) / (1.0 - volumeFloor);
    interference = clamp(interference, 0.0, 1.0);

    if (interference > 0.0)
      uv *= (0.03 - interference * 0.02999);
  }

  return noiseLevel * rand(uv + float(u_phase));
}