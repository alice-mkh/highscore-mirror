uniform float Padding;

#define NTSC_WIDTH 1280.0

void hs_main() {
  float baseWidth = u_originalSize.x - u_overscan.x - u_overscan.z;
  float width = floor(u_originalSize.x * NTSC_WIDTH / baseWidth + 0.5);

  width = min(width, u_passOutputEncodeSize.x) + Padding * 2.0 * NTSC_WIDTH / baseWidth;

  float start = floor((u_passOutputEncodeSize.x - width) / 2.0);

  start *= u_passOutputEncodeSize.z;
  width *= u_passOutputEncodeSize.z;

  v_texCoord.x = (v_texCoord.x * width) + start;
}