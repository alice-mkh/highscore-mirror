out float interlaceScale;

void hs_main() {
  if (u_sourceSize.y > 360.0) {
    interlaceScale = 0.5;
  } else {
    interlaceScale = 1.0;
  }

  v_texCoord *= vec2(1.0, interlaceScale) * 1.0001;
}