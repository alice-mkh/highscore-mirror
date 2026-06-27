float getNominalWidth() {
  float width = u_originalSize.x - u_overscan.x - u_overscan.z;

  if (u_platform == PLATFORM_NINTENDO_64 && width < 480.0)
    return width * 0.5;

  // See https://www.youtube.com/watch?v=g51QqurGqg0
  if (u_platform == PLATFORM_PC_ENGINE && (width > 340.0 && width < 342.0))
    return 341.3333333;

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