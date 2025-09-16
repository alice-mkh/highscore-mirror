#include "defs.inc"

uniform float Brightness;
uniform float Contrast;
uniform float Saturation;
uniform bool Quilez;

#include "yuv.inc"

// Source: iquilezles.org/articles/texture/
vec4 getTexel(sampler2D tex, vec4 size, vec2 uv) {
  if (Quilez) {
    uv.x = uv.x * size.x + 0.5;
    float i = floor(uv.x);
    float f = uv.x - i;
    uv.x = i + f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    uv.x = (uv.x - 0.5) * size.z;
  }

  return texture(tex, uv);
}

vec4 hs_main() {
  vec3 rgb;

  if (SignalType == SIGNAL_RGB) {
    rgb = getTexel(u_source, u_sourceSize, v_texCoord).rgb;
  } else {
    vec3 yuv = getTexel(u_source, u_sourceSize, v_texCoord).xyz;

    float brightness = (Brightness - 1.0) * 0.25;
    float contrast = 1.0 + (Contrast - 1.0) * 0.25;

    yuv.x = yuv.x * contrast + brightness;
    yuv.yz *= Saturation;

    rgb = yuv2rgb(yuv);
  }

  rgb = clamp(rgb, 0.0, 1.0);

  return vec4(rgb, 0.0);
}