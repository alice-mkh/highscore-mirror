#include "defs.inc"
#include "yuv.inc"

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB) {
    // Next passes will do postprocessing in YUV
    vec3 rgb = texture(u_source, v_texCoord).rgb;

    return vec4(rgb2yuv(rgb), 0.0);
  }

  vec3 yiq = texture(u_source, v_texCoord).xyz;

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