#include "defs.inc"
#include "scale.inc"

#define TAPS 8

in float taps[TAPS + 1];
in float chromaGain;

vec4 separateNotch(vec2 colorburst) {
  vec2 dx = vec2(u_sourceSize.z, 0.0);
  float luma = 0.0;
  float sum = 0.0;

  for (int i = 1; i <= TAPS; i++) {
    float signal1 = texture(u_source, v_texCoord - dx * float(i)).x;
    float signal2 = texture(u_source, v_texCoord + dx * float(i)).x;

    luma += (signal1 + signal2) * taps[i];
    sum += taps[i] * 2.0;
  }

  float signal = texture(u_source, v_texCoord).x;

  luma += signal * taps[0];
  sum += taps[0];

  luma /= sum;

  float chroma = signal - luma;

  return vec4(luma, chroma * colorburst * 2.0 * chromaGain, 0.0);
}

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB)
    return texture(u_source, v_texCoord);

  vec2 colorburst = texture(u_passOutputColorburst, v_texCoord).zw;

  if (SignalType == SIGNAL_SVIDEO) {
    vec2 signal = texture(u_source, v_texCoord).xy;

    return vec4(signal.x, signal.y * colorburst * 2.0 * chromaGain, 0.0);
  }

  if (u_colorburst.x <= 0.0)
    return vec4(texture(u_source, v_texCoord).x, 0.0, 0.0, 0.0);

  return separateNotch(colorburst);
}