uniform float Padding;

float getScale(float baseWidth) {
  return 1280.0 / baseWidth; // 4 for 320px or 5 for 256px
}

void hs_main() {
  float baseWidth = u_originalSize.x - u_overscan.x - u_overscan.z;
  float scale = getScale(baseWidth);
  float width = floor(u_originalSize.x * scale + 0.5);

  width = min(width, u_passOutputEncodeSize.x) + Padding * 2.0 * scale;

  float start = floor((u_passOutputEncodeSize.x - width) / 2.0);

  start *= u_passOutputEncodeSize.z;
  width *= u_passOutputEncodeSize.z;

  v_texCoord.x = (v_texCoord.x * width) + start;
}