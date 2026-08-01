uniform float TVAspectRatio;

out vec2 letterboxingScale;
out float scanlineOpacity;
out vec2 fieldOffset;

#define LINE_MIN_HEIGHT 4.0 / 3.0
#define LINE_MAX_HEIGHT 8.0 / 3.0

#define REVERSE_LERP(x,a,b) (((x)-(a))/((b)-(a)))

void hs_main() {
  v_texCoord *= 1.0001;

  letterboxingScale = vec2(1.0);

  if (u_aspectRatio > TVAspectRatio)
    letterboxingScale.y = TVAspectRatio / u_aspectRatio;
  else
    letterboxingScale.x = u_aspectRatio / TVAspectRatio;

  if (u_cropOverscan)
    letterboxingScale *= 1.0 - (u_overscan.xy + u_overscan.zw) * u_originalSize.zw;

  if (u_originalSize.y < 300.0) {
    float lineHeight = u_outputSize.y * u_sourceSize.w;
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