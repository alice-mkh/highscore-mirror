out vec2 originalTexCoord;

float getScale(float baseWidth) {
  return ceil(1280.0 / baseWidth / 2.0) * 2.0; // 4 for 320px or 6 for 256px
}

void hs_main() {
  float baseWidth = u_originalSize.x - u_overscan.x - u_overscan.z;
  float scale = getScale(baseWidth);
  float width = floor(u_originalSize.x * scale + 0.5);

  width = min(width, u_outputSize.x);

  float start = floor((u_outputSize.x - width) / 2.0);

  originalTexCoord = v_texCoord;

  v_texCoord.x = (v_texCoord.x - start * u_outputSize.z) / (width * u_outputSize.z);

  v_texCoord.x *= 1.0001;
}