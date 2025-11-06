uniform float TVAspectRatio;
uniform float MaskSize;              // 1.0, goes from 1.0 to 2.0

out vec2 letterboxingScale;
out float maskSize;
out float maskOpacity;

#define MASK_OPACITY_MIN_HEIGHT 800.0
#define MASK_OPACITY_MAX_HEIGHT 1200.0

void hs_main() {
  v_texCoord *= 1.0001;

  letterboxingScale = vec2(1.0);

  if (u_aspectRatio > TVAspectRatio)
    letterboxingScale.y = TVAspectRatio / u_aspectRatio;
  else
    letterboxingScale.x = u_aspectRatio / TVAspectRatio;

  if (u_cropOverscan)
    letterboxingScale *= 1.0 - (u_overscan.xy + u_overscan.zw) * u_originalSize.zw;

  float range = MASK_OPACITY_MAX_HEIGHT - MASK_OPACITY_MIN_HEIGHT;
  float effectiveOverscanLines = 0.0;

  if (u_cropOverscan)
    effectiveOverscanLines = u_overscan.y + u_overscan.w;

  float effectiveHeight = u_viewportSize.y * (u_sourceSize.y - effectiveOverscanLines) * u_sourceSize.w;
  maskOpacity = clamp((effectiveHeight - MASK_OPACITY_MIN_HEIGHT) / range, 0.0, 1.0);

  maskSize = min(
    MaskSize * u_scaleFactor,
    max(1.0, ceil(min(u_outputSize.x, u_outputSize.y) / u_scaleFactor / u_scaleFactor / 400.0))
  );
}