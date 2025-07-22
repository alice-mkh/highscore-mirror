#define NTSC_WIDTH 1280.0

void hs_main() {
  float baseWidth = u_originalSize.x - u_overscan.x - u_overscan.z;
  float width = floor(u_originalSize.x * NTSC_WIDTH / baseWidth + 0.5);

  width = min(width, u_outputSize.x);

  float start = floor((u_outputSize.x - width) / 2.0);

  v_texCoord.x = (v_texCoord.x - start * u_outputSize.z) / (width * u_outputSize.z);

  v_texCoord.x *= 1.0001;
}