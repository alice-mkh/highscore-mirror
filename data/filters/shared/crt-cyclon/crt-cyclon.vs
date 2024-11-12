out vec2 scale;

void hs_main() {
  scale = vec2(1.0, 1.0);

  if (u_sourceSize.y > 360.0)
    scale.y = 2.0;

  v_texCoord *= 1.0001 / scale;
}