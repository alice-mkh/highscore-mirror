uniform float Noise;

// Copied from https://stackoverflow.com/a/4275343
float rand(vec2 uv) {
  return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453) * 2.0 - 1.0;
}

float getRFNoise(vec2 uv) {
  float noiseLevel = mix(0.025, 0.08, Noise * Noise * 0.5);

  if (Noise > 1.5) {
    float interference = clamp(u_volume * u_volume, 0.0, 1.0);

    if (interference > 0.0)
      uv *= (0.03 - interference * 0.00999);
  }

  return noiseLevel * rand(uv + float(u_phase));
}