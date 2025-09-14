out vec2 originalTexCoord;

#include "scale.inc"

void hs_main() {
  float scale = getScale();
  float width = floor(u_originalSize.x * scale + 0.5);

  width = min(width, u_outputSize.x);

  float start = floor((u_outputSize.x - width) / 2.0);

  originalTexCoord = v_texCoord;

  v_texCoord.x = (v_texCoord.x - start * u_outputSize.z) / (width * u_outputSize.z);

  v_texCoord.x *= 1.0001;
}