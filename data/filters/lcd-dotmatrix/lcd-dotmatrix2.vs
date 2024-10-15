_OUT_ vec2 integerSize;

void hs_main() {
  float scaleFactor = max(floor((u_outputSize.y + 1.0) / u_originalSize.y), 1.0);

  integerSize = u_originalSize * scaleFactor - vec2(1.0);
}