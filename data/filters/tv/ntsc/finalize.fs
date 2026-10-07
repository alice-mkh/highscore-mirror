#include "defs.inc"

uniform float Brightness;
uniform float Contrast;
uniform float Saturation;

#include "yuv.inc"

vec4 hs_main() {
  float brightness = (Brightness - 1.0) * 0.25;
  float contrast = 1.0 + (Contrast - 1.0) * 0.25;

  vec3 yuv = texture(u_source, v_texCoord).xyz;

  yuv.x = yuv.x * contrast + brightness;
  yuv.yz *= Saturation;

  vec3 rgb = yuv2rgb(yuv);

#if CLAMP
  rgb = clamp(rgb, 0.0, 1.0);
#else
  rgb = max(rgb, 0.0);
#endif

  return vec4(rgb, 0.0);
}