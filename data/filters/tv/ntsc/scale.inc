float getScale() {
  float baseWidth = u_originalSize.x - u_overscan.x - u_overscan.z;
  int w = int(baseWidth);

  if (w == 256 || w == 512 || w == 1024)
    return 1024.0 / baseWidth;

  if (w == 160 || w == 320 || w == 640)
    return 640.0 / baseWidth;

  if (w == 264 || w == 528 || w == 1056)
    return 1056.0 / baseWidth;

  if (w == 330 || w == 660 || w == 1320)
    return 1320.0 / baseWidth;

  return 2.0;
}