#include "defs.inc"

#define TAPS 8

in float taps[TAPS + 1];

vec4 hs_main() {
  vec3 ret = vec3(0.0);
  vec3 sum = vec3(0.0);

  vec2 dx = vec2(u_sourceSize.z, 0.0);

  for (int i = 1; i <= TAPS; i++) {
    vec3 tex1 = texture(u_source, v_texCoord - dx * float(i)).xyz;
    vec3 tex2 = texture(u_source, v_texCoord + dx * float(i)).xyz;

    ret.x += (tex1.x + tex2.x) * taps[i];
    sum += taps[i] * 2.0;
  }

  vec4 tex = texture(u_source, v_texCoord);

  ret.x += tex.x * taps[0];
  sum += taps[0];

  ret /= sum;

  return vec4(ret.x, tex.yzw);
}