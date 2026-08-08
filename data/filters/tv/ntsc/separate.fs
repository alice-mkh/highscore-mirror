// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

#include "defs.inc"

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB)
    return texture(u_source, v_texCoord);

  vec2 colorburst = texture(u_passOutputColorburst, v_texCoord).zw;

  if (SignalType == SIGNAL_SVIDEO) {
    vec2 signal = texture(u_source, v_texCoord).xy;

    return vec4(signal.x, signal.y * colorburst * 4.0, 0.0);
  }

  float signal = texture(u_source, v_texCoord).x;

  return vec4(signal, signal * colorburst * 4.0, 0.0);
}