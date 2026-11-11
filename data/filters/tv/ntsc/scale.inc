float getScale() {
  float width = u_originalSize.x - u_overscan.x - u_overscan.z;

  if (width < 200.0)
    return 4.0;

  if (width < 300.0)
    return 3.0;

  if (width < 400.0)
    return 2.0;

  if (width < 600.0)
    return 1.5;

  if (width < 800.0)
    return 1.0;

  return 0.75;
}

float inverseLerp(float a, float b, float r) {
  return (r - a) / (b - a);
}

float getChromaGain() {
  if (SignalType == SIGNAL_RF) {
    // Since RF bandwidth is so low, we can't use a uniform gain for everything
    // like we can for composite/s-video, and instead have to scale it
    // For NTSC we want 7 on N64 and 4.5 on NES, for PAL 7 and 4
    // N64 has scale 1, chroma cycle 3.4 on NTSC, 2.8 on PAL
    // NES has scale 3, chroma cycle 1.5 on NTSC, 1.2 on PAL
    // we multiply them together, so:
    // NES: 4.5 (NTSC), 3.6 (PAL) -> 9
    // N64: 3.4 (NTSC), 2.8 (PAL) -> 14

    if (u_region == REGION_PAL)
      return mix(4.5, 7.0, inverseLerp(3.6, 2.8, getScale() * u_colorburst.x));
    else
      return mix(4.0, 7.0, inverseLerp(4.5, 3.4, getScale() * u_colorburst.x));
  }

  return (u_region == REGION_PAL) ? 2.5 : 2.0;
}