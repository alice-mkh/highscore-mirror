#include "defs.inc"

#define TAPS 8

in float taps[TAPS + 1];

vec4 hs_main() {
  if (SignalType >= SIGNAL_RGB)
    return texture(u_source, v_texCoord);

  vec2 chroma = vec2(0.0);
  float sum = 0.0;

  vec2 dx = vec2(u_sourceSize.z, 0.0);

  for (int i = 1; i <= TAPS; i++) {
    vec2 chroma1 = texture(u_source, v_texCoord - dx * float(i)).yz;
    vec2 chroma2 = texture(u_source, v_texCoord + dx * float(i)).yz;

    chroma += (chroma1 + chroma2) * taps[i];
    sum += taps[i] * 2.0;
  }

  vec4 tex = texture(u_source, v_texCoord);

  chroma += tex.yz * taps[0];
  sum += taps[0];

  return vec4(tex.x, chroma / sum, tex.w);
}