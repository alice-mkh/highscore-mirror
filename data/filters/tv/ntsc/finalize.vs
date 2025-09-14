uniform float Padding;

#include "scale.inc"

void hs_main() {
  float scale = getScale();
  float width = floor(u_originalSize.x * scale + 0.5);

  width = min(width, u_passOutputColorburstSize.x) + Padding * 2.0 * scale;

  float start = floor((u_passOutputColorburstSize.x - width) / 2.0);

  start *= u_passOutputColorburstSize.z;
  width *= u_passOutputColorburstSize.z;

  v_texCoord.x = (v_texCoord.x * width) + start;
}