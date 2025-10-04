float getNominalWidth() {
  float effectiveWidth = u_originalSize.x - u_overscan.x - u_overscan.z;

  if (u_platform == PLATFORM_PLAYSTATION) {
    if (effectiveWidth < 300.0)
      return 256.0;

    if (effectiveWidth < 365.0)
      return 320.0;

    if (effectiveWidth < 450.0)
      return 384.0;

    if (effectiveWidth < 600.0)
      return 512.0;

    return 640.0;
  }

  return effectiveWidth;
}

float getScale() {
  float effectiveWidth = getNominalWidth();
  int w = int(effectiveWidth);

  if (w == 256 || w == 512)
    return 1024.0 / effectiveWidth;

  if (w == 160 || w == 320)
    return 640.0 / effectiveWidth;

  if (w == 640)
    return 1280.0 / effectiveWidth;

  if (w == 192 || w == 384)
    return 768.0 / effectiveWidth;

  return 2.0;
}

float getTapSpacing() {
  float effectiveWidth = getNominalWidth();

  if (effectiveWidth > 550.0)
    return 2.0;

  return 1.0;
}