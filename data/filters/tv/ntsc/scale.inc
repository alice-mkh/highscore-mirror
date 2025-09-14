float getScale() {
  float baseWidth = u_originalSize.x - u_overscan.x - u_overscan.z;

  return ceil(1280.0 / baseWidth / 2.0) * 2.0; // 4 for 320px or 6 for 256px
}
