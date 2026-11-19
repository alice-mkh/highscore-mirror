#include "defs.inc"
#include "scale.inc"

out vec2 dx;
out vec2 dy;
out float chromaGain;

float getLineLength() {
  float lineOffset = abs(u_colorburst.y);

  // MD, SMS, Atari etc
  if (lineOffset < 0.01)
    return 228.0;

  // NES, SNES
  if (lineOffset < 0.41)
    return 227.0 + 1.0 / 3.0;

  // Broadcast
  return 227.5;
}

void hs_main() {
  float lineDifference = (227.5 - getLineLength());
  float cycleLength = u_colorburst.x * getScale();

  dx = u_sourceSize.zw * vec2(cycleLength * 0.5, 0.0);
  dy = u_sourceSize.zw * vec2(cycleLength * lineDifference, 1.0);

  chromaGain = getChromaGain();

  v_texCoord.x *= 1.0001;
}