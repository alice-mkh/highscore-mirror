#define NTSC_WIDTH 1280.0

out vec2 paddedWidth;
out vec2 paddingStart;

void hs_main() {
  float baseWidth = u_originalSize.x - u_overscan.x - u_overscan.z;
  float width = floor(u_originalSize.x * NTSC_WIDTH / baseWidth + 0.5);

  width = min(width, u_outputSize.x);

  paddedWidth = vec2(width, u_outputSize.y);
  paddingStart = floor((u_outputSize.xy - paddedWidth) / vec2(2.0));

  v_texCoord = (v_texCoord - paddingStart * u_outputSize.zw) / (paddedWidth * u_outputSize.zw);
}