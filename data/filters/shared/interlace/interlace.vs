out float interlace;

void hs_main() {
  interlace = (u_originalSize.y > 360.0) ? 1.0 : 0.0;
}