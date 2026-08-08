#include "defs.inc"

#define TAPS 8

in float filter[TAPS + 1];

vec4 hs_main() {
  if (SignalType >= SIGNAL_RGB)
    return texture(u_source, v_texCoord);

  vec2 ret = vec2(0.0);
  vec2 sum = vec2(0.0);

  vec2 dx = vec2(u_sourceSize.z, 0.0);

  for (int i = 1; i <= TAPS; i++) {
    vec2 tex1 = texture(u_source, v_texCoord - dx * float(i)).yz;
    vec2 tex2 = texture(u_source, v_texCoord + dx * float(i)).yz;

    ret += (tex1 + tex2) * filter[i];
    sum += filter[i] * 2.0;
  }

  vec4 tex = texture(u_source, v_texCoord);

  ret += tex.yz * filter[0];
  sum += filter[0];

  ret /= sum;

  return vec4(tex.x, ret, tex.w);
}