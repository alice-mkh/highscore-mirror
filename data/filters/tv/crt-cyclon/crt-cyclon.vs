uniform float TVAspectRatio;
uniform float MaskSize;              // 1.0, goes from 1.0 to 2.0

out vec2 letterboxingScale;
out float maskSize;

void hs_main() {
  v_texCoord *= 1.0001;

  letterboxingScale = vec2(1.0);

  if (u_aspectRatio > TVAspectRatio)
    letterboxingScale.y = TVAspectRatio / u_aspectRatio;
  else
    letterboxingScale.x = u_aspectRatio / TVAspectRatio;

  if (u_cropOverscan)
    letterboxingScale *= 1.0 - (u_overscan.xy + u_overscan.zw) * u_originalSize.zw;

  maskSize = min(
    MaskSize * u_scaleFactor,
    max(1.0, ceil(min(u_outputSize.x, u_outputSize.y) / u_scaleFactor / u_scaleFactor / 400.0))
  );
}