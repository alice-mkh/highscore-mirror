#include "defs.inc"
#include "scale.inc"

#define TAPS 8

in vec2 filters[TAPS + 1];

vec4 separateNotch(vec2 colorburst) {
  vec2 dx = vec2(u_sourceSize.z, 0.0);
  vec2 yc = vec2(0.0);
  vec2 sum = vec2(0.0);

  for (int i = 1; i <= TAPS; i++) {
    vec2 signal1 = texture(u_source, v_texCoord - dx * float(i)).xx;
    vec2 signal2 = texture(u_source, v_texCoord + dx * float(i)).xx;

    yc += (signal1 + signal2) * filters[i];
    sum += filters[i] * 2.0;
  }

  vec2 signal = texture(u_source, v_texCoord).xx;

  yc += signal * filters[0];
  sum += filters[0];

  yc /= sum;

  float multiplier;

  if (SignalType == SIGNAL_RF)
    multiplier = 1.2;
  else if (u_region == REGION_PAL)
    multiplier = 0.9;
  else
    multiplier = 0.7;

  return vec4(yc.x, -yc.y * colorburst * multiplier, 0.0);
}

#if YC_SEPARATION == YC_COMB
vec4 comb(float signal1, float signal2, vec2 colorburst) {
  float luma = (signal1 + signal2) / 2.0;
  float chroma = (signal1 - signal2);

  return vec4(luma, chroma * colorburst * 2.0, 0.0);
}

vec4 separateComb(vec2 colorburst) {
  float cycleLength = u_colorburst.x;
  float lineOffset = u_colorburst.y;

  // Depending on how colorbursts are lined up, we may need to sample above or with an offset
  // Normally this has to do with the line lengths, but we don't have that information
  // TODO figure out the right value for PAL
  vec2 dx = vec2(u_sourceSize.z * cycleLength * getScale() * 0.5, 0.0);
  vec2 dy = vec2(u_sourceSize.z * cycleLength * getScale() * (0.5 - lineOffset), u_sourceSize.w);

  float signal_u = texture(u_source, v_texCoord - dy).x;
  float signal = texture(u_source, v_texCoord).x;

  return comb(signal, signal_u, colorburst);
}
#endif

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB)
    return texture(u_source, v_texCoord);

  vec2 colorburst = texture(u_passOutputColorburst, v_texCoord).zw;

  if (SignalType == SIGNAL_SVIDEO) {
    vec2 signal = texture(u_source, v_texCoord).xy;

    return vec4(signal.x, signal.y * colorburst * (u_region == REGION_PAL ? 4.5 : 3.0), 0.0);
  }

#if YC_SEPARATION == YC_COMB
  return separateComb(colorburst);
#else
  return separateNotch(colorburst);
#endif
}