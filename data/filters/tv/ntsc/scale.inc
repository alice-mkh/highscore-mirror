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