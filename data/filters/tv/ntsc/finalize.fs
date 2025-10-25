#include "defs.inc"

uniform float Brightness;
uniform float Contrast;
uniform float Saturation;
uniform bool Linearize;

#include "yuv.inc"

vec4 hs_main() {
  vec3 rgb;

  if (SignalType == SIGNAL_RGB) {
    rgb = texture(u_source, v_texCoord).rgb;
  } else {
    vec3 yuv = texture(u_source, v_texCoord).xyz;

    float brightness = (Brightness - 1.0) * 0.25;
    float contrast = 1.0 + (Contrast - 1.0) * 0.25;

    yuv.x = yuv.x * contrast + brightness;
    yuv.yz *= Saturation;

    rgb = yuv2rgb(yuv);
  }

  rgb = clamp(rgb, 0.0, 1.0);

  if (Linearize)
    rgb *= rgb;

  return vec4(rgb, 0.0);
}