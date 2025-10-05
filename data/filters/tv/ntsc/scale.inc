float getNominalWidth() {
  float effectiveWidth = u_originalSize.x - u_overscan.x - u_overscan.z;

  if (u_platform == PLATFORM_NINTENDO_64) {
    if (effectiveWidth < 480.0)
      return 320.0;

    return 640.0;
  }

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

  if (u_platform == PLATFORM_SEGA_SATURN) {
    if (effectiveWidth < 330.0)
      return 320.0;

    if (effectiveWidth < 400.0)
      return 352.0;

    if (effectiveWidth < 660.0)
      return 640.0;

    return 704.0;
  }

  return effectiveWidth;
}

float getScale() {
  float effectiveWidth = getNominalWidth();
  int w = int(effectiveWidth);

  if (w == 256 || w == 512 || w == 1024)
    return 1024.0 / effectiveWidth;

  if (w == 160 || w == 320 || w == 640)
    return 640.0 / effectiveWidth;

  if (w == 341)
    return 1023.0 / effectiveWidth;

  if (w == 352 || w == 704)
    return 704.0 / effectiveWidth;

  if (w == 384)
    return 1152.0 / effectiveWidth;

  return 2.0;
}