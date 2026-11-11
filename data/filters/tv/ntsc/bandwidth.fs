#include "defs.inc"
#include "noise.inc"

#define TAPS 4

in float taps[TAPS + 1];

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB)
    return texture(u_source, v_texCoord);

  vec3 ret = vec3(0.0);
  float sum = 0.0;

  vec2 dx = vec2(u_sourceSize.z, 0.0);

  for (int i = 1; i <= TAPS; i++) {
    vec3 tex1 = texture(u_source, v_texCoord - dx * float(i)).xyz;
    vec3 tex2 = texture(u_source, v_texCoord + dx * float(i)).xyz;

    ret += (tex1 + tex2) * taps[i];
    sum += taps[i] * 2.0;
  }

  vec4 tex = texture(u_source, v_texCoord);

  ret += tex.xyz * taps[0];
  sum += taps[0];

  ret /= sum;

  if (SignalType == SIGNAL_RF)
    ret += getRFNoise(v_texCoord);

  return vec4(ret, tex.w);
}