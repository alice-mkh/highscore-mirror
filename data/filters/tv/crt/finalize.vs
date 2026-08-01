out float maskOpacity;

#define MASK_OPACITY_MIN_HEIGHT 800.0
#define MASK_OPACITY_MAX_HEIGHT 1050.0

#define REVERSE_LERP(x,a,b) (((x)-(a))/((b)-(a)))

void hs_main() {
  float effectiveOverscanLines;

  if (u_cropOverscan)
    effectiveOverscanLines = u_overscan.y + u_overscan.w;
  else
    effectiveOverscanLines = 0.0;

  float effectiveHeight = u_viewportSize.y * (u_originalSize.y - effectiveOverscanLines) * u_originalSize.w;
  maskOpacity = clamp(REVERSE_LERP(effectiveHeight, MASK_OPACITY_MIN_HEIGHT, MASK_OPACITY_MAX_HEIGHT), 0.0, 1.0);
}