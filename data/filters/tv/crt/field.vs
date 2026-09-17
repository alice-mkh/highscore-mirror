#include "defs.inc"

out float scanlineOpacity;
out vec2 fieldOffset;

void hs_main() {
  v_texCoord *= 1.0001;

  if (u_originalSize.y < 300.0 && !u_blurred) {
    float lineHeight = u_outputSize.y * u_passOutputRefSize.w;
    scanlineOpacity = clamp(REVERSE_LERP(lineHeight, LINE_MIN_HEIGHT, LINE_MAX_HEIGHT), 0.0, 1.0);
  } else {
    scanlineOpacity = 0.0;
  }

  if (u_interlaced) {
    if (u_field == FIELD_ODD)
      fieldOffset = vec2(0.0, u_originalSize.w) * 0.25;
    else
      fieldOffset = -vec2(0.0, u_originalSize.w) * 0.25;
  } else {
    fieldOffset = vec2(0.0);
  }
}