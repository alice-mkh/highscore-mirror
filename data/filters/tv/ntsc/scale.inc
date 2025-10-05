float getNominalWidth() {
  float width = u_originalSize.x - u_overscan.x - u_overscan.z;

  if (u_platform == PLATFORM_NINTENDO_64) {
    if (width < 480.0)
      return 320.0;

    return 640.0;
  }

  if (u_platform == PLATFORM_PLAYSTATION) {
    if (width < 300.0)
      return 256.0;

    if (width < 365.0)
      return 320.0;

    if (width < 450.0)
      return 384.0;

    if (width < 600.0)
      return 512.0;

    return 640.0;
  }

  if (u_platform == PLATFORM_SEGA_SATURN) {
    if (width < 330.0)
      return 320.0;

    if (width < 400.0)
      return 352.0;

    if (width < 660.0)
      return 640.0;

    return 704.0;
  }

  return width;
}

float getScale() {
  float width = getNominalWidth();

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