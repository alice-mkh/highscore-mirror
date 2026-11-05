#include "defs.inc"

#define TAPS 8

uniform float Sharpness;

in vec2 taps[TAPS + 1];

vec4 hs_main() {
  vec3 yuv = vec3(0.0);
  vec3 sum = vec3(0.0);

  vec2 dx = vec2(u_sourceSize.z, 0.0);

  for (int i = 1; i <= TAPS; i++) {
    vec3 yuv1 = texture(u_source, v_texCoord - dx * float(i)).xyz;
    vec3 yuv2 = texture(u_source, v_texCoord + dx * float(i)).xyz;

    yuv += (yuv1 + yuv2) * taps[i].xyy;

    sum += taps[i].xyy * 2.0;
  }

  vec4 tex = texture(u_source, v_texCoord);

  yuv += tex.xyz * taps[0].xyy;
  sum += taps[0].xyy;

  return vec4(yuv / sum, tex.w);
}