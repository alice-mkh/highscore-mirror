// Dotmatrix shader
// Author: Alice Mikhaylenko
// This shader emulates a monochrome LCD screen
// License: GPL-3.0-or-later

_OUT_ vec2 integerSize;
_OUT_ vec2 pixelSize;
_OUT_ float scaleFactor;

void hs_main() {
  scaleFactor = max(floor((u_outputSize.y + 1.0) / u_inputSize.y), 1.0);

  integerSize = u_inputSize.xy * scaleFactor;
  pixelSize = vec2(scaleFactor);

  gl_Position = u_mvp * vec4((position * integerSize - vec2(1.0)) * u_outputSize.zw, 0, 1);
}