uniform float TVAspectRatio;

out vec2 scale;
out vec2 letterboxingScale;

void hs_main() {
  scale = vec2(1.0, 1.0);

  if (u_sourceSize.y > 360.0)
    scale.y = 2.0;

  v_texCoord *= 1.0001 / scale;

  if (u_aspectRatio > TVAspectRatio)
    letterboxingScale.y = TVAspectRatio / u_aspectRatio;
  else
    letterboxingScale.x = u_aspectRatio / TVAspectRatio;
}