#include "defs.inc"

#define TAPS 8

in float taps[TAPS + 1];

uniform bool CombFilter;

vec4 hs_main() {
  if (SignalType >= SIGNAL_SVIDEO || !CombFilter)
    return texture(u_source, v_texCoord);

  vec2 c = vec2(0.0);
  float sum = 0.0;

  vec2 dx = vec2(u_sourceSize.z, 0.0);

  for (int i = 1; i <= TAPS; i++) {
    vec2 c1 = texture(u_source, v_texCoord - dx * float(i)).yz;
    vec2 c2 = texture(u_source, v_texCoord + dx * float(i)).yz;

    c += (c1 + c2) * taps[i];

    sum += taps[i] * 2.0;
  }

  vec4 tex = texture(u_source, v_texCoord);

  c += tex.yz * taps[0];
  sum += taps[0];

  return vec4(tex.x, c / sum, tex.w);
}