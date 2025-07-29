uniform float Padding;

float getScale(float baseWidth) {
  return 1280.0 / baseWidth; // 4 for 320px or 5 for 256px
}

void hs_main() {
  float baseWidth = u_originalSize.x - u_overscan.x - u_overscan.z;
  float scale = getScale(baseWidth);
  float width = floor(u_originalSize.x * scale + 0.5);

  width = min(width, u_passOutputColorburstSize.x) + Padding * 2.0 * scale;

  float start = floor((u_passOutputColorburstSize.x - width) / 2.0);

  start *= u_passOutputColorburstSize.z;
  width *= u_passOutputColorburstSize.z;

  v_texCoord.x = (v_texCoord.x * width) + start;
}