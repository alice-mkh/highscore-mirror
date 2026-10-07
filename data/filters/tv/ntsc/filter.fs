#include "defs.inc"
#include "yuv.inc"

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB) {
    // Next passes will apply some conversions in YUV
    vec3 rgb = texture(u_source, v_texCoord).rgb;

    return vec4(rgb2yuv(rgb), 0.0);
  }

  vec3 yiq = texture(u_source, v_texCoord).xyz;

#if YC_SEPARATION == YC_SUBTRACT
  if (SignalType <= SIGNAL_COMPOSITE) {
    vec2 colorburst = texture(u_passOutputColorburst, v_texCoord).zw;

    float multiplier;

    if (SignalType == SIGNAL_RF)
      multiplier = (u_region == REGION_PAL) ? 0.9 : 1.0;
    else
      multiplier = (u_region == REGION_PAL) ? 1.1 : 1.65;

    // Re-modulate chroma and subtract it from luma to cancel out crosstalk
    // See https://forums.nesdev.org/viewtopic.php?p=79812#p79812
    vec2 chroma = yiq.yz * colorburst * multiplier;
    yiq.x -= (chroma.x + chroma.y) / 2.0;
  }
#endif

  if (u_region == REGION_PAL) {
    // Delay-line technique - remove Hanover bars by averaging chroma from
    // the current line and the one above, at the cost of reduced vertical
    // color resolution
    vec2 dy = vec2(0.0, u_originalSize.w);
    vec3 yiq2 = texture(u_source, v_texCoord - dy).xyz;
    yiq.yz = mix(yiq.yz, yiq2.yz, 0.5);
  }

  return vec4(yiq, 0.0);
}