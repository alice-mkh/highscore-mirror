#include "defs.inc"

out vec2 pos;

void hs_main() {
  v_texCoord *= 1.0001;
  pos = v_texCoord * u_outputSize.xy;
}