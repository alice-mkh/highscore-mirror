#include "defs.inc"
#include "noise.inc"

#define TAPS 4

in float filter[TAPS + 1];
in vec2 tapDistance;

vec4 hs_main() {
  vec4 ret = vec4(0.0);
  vec4 sum = vec4(0.0);

  vec2 dx = vec2(tapDistance.x, 0.0);
  vec2 dx2 = vec2(tapDistance.y, 0.0);

  for (int i = 1; i <= TAPS; i++) {
    vec4 tex1 = texture(u_source, v_texCoord - dx * float(i));
    vec4 tex2 = texture(u_source, v_texCoord + dx * float(i));

    if (SignalType == SIGNAL_SVIDEO) {
      tex1.y = texture(u_source, v_texCoord - dx2 * float(i)).y;
      tex2.y = texture(u_source, v_texCoord + dx2 * float(i)).y;
    }

    ret += (tex1 + tex2) * filter[i];
    sum += filter[i] * 2.0;
  }

  ret += texture(u_source, v_texCoord) * filter[0];
  sum += filter[0];

  ret /= sum;

  if (SignalType == SIGNAL_RF)
    ret += getRFNoise(v_texCoord);

  return ret;
}