#include "defs.inc"
#include "scale.inc"

out float chromaGain;
out float offset;

float getOffset() {
  float lineOffset = u_colorburst.y;

  float offsetBase = abs(lineOffset);

  if (offsetBase < 0.01)
    return -2.0; // or 2.0, either works

  if (offsetBase < 0.11)
    return -2.0 * sign(lineOffset);

  if (offsetBase < 0.41)
    return -1.0 * sign(lineOffset);

  return 0.0;
}

void hs_main() {
  chromaGain = getChromaGain();
  offset = getOffset();
}