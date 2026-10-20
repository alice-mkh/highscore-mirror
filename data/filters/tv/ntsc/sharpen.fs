#include "defs.inc"

#define TAPS 8

uniform float Sharpness;

in float taps[TAPS + 1];

vec4 hs_main() {
  float luma = 0.0;
  float sum = 0.0;

  vec2 dx = vec2(u_sourceSize.z, 0.0);

  for (int i = 1; i <= TAPS; i++) {
    float luma1 = texture(u_source, v_texCoord - dx * float(i)).x;
    float luma2 = texture(u_source, v_texCoord + dx * float(i)).x;

    luma += (luma1 + luma2) * taps[i];

    sum += taps[i] * 2.0;
  }

  vec4 tex = texture(u_source, v_texCoord);

  luma += tex.x * taps[0];
  sum += taps[0];

  return vec4(luma / sum, tex.yzw);
}