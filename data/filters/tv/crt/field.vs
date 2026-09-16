#include "defs.inc"

out vec2 letterboxingScale;
out float scanlineOpacity;
out vec2 fieldOffset;

void hs_main() {
  v_texCoord *= 1.0001;

  letterboxingScale = vec2(1.0);

  if (u_aspectRatio > TV_ASPECT_RATIO)
    letterboxingScale.y = TV_ASPECT_RATIO / u_aspectRatio;
  else
    letterboxingScale.x = u_aspectRatio / TV_ASPECT_RATIO;

  if (u_cropOverscan)
    letterboxingScale *= 1.0 - (u_overscan.xy + u_overscan.zw) * u_originalSize.zw;

  if (u_originalSize.y < 300.0) {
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