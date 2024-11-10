out float interlacedHeight;

void hs_main() {
  if (u_originalSize.y > 360.0)
    interlacedHeight = u_originalSize.y / 2.0;
  else
    interlacedHeight = -1.0;
}