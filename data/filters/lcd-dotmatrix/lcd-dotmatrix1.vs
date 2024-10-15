_OUT_ vec2 integerSize;
_OUT_ vec2 pixelSize;
_OUT_ float viewportPixelSize;

void hs_main() {
  float scaleFactor = max(floor((u_outputSize.y + 1.0) / u_inputSize.y), 1.0);

  integerSize = u_inputSize * scaleFactor;
  pixelSize = vec2(scaleFactor);
  viewportPixelSize = u_viewportSize.y / u_inputSize.y;

  gl_Position = u_mvp * vec4((position * integerSize - vec2(1.0)) / u_outputSize, 0, 1);
}