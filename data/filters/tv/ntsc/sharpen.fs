#include "defs.inc"

#define TAPS 16

in float filter[TAPS + 1];

vec4 hs_main() {
  vec3 ret = vec3(0.0);
  vec3 sum = vec3(0.0);

  vec2 dx = vec2(u_sourceSize.z, 0.0);

  for (int i = 1; i <= TAPS; i++) {
    vec3 tex1 = texture(u_source, v_texCoord - dx * float(i)).xyz;
    vec3 tex2 = texture(u_source, v_texCoord + dx * float(i)).xyz;

    if (SignalType == SIGNAL_RGB)
      ret += (tex1 + tex2) * filter[i];
    else
      ret.x += (tex1.x + tex2.x) * filter[i];

    sum += filter[i] * 2.0;
  }

  vec4 tex = texture(u_source, v_texCoord);

  if (SignalType == SIGNAL_RGB)
    ret += tex.xyz * filter[0];
  else
    ret.x += tex.x * filter[0];

  sum += filter[0];

  ret /= sum;

  if (SignalType == SIGNAL_RGB)
    return vec4(ret, tex.w);
  else
    return vec4(ret.x, tex.yzw);
}