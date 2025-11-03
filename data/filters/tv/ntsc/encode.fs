// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

#include "defs.inc"

in vec2 originalTexCoord;

vec4 getTexel(sampler2D tex, vec4 size, vec2 uv) {
  uv.x = (floor(uv.x * size.x) + 0.5) * size.z;

  return texture(tex, uv);
}

bool useLinearFilter() {
  return u_region == REGION_NTSC &&
         (u_platform == PLATFORM_ATARI_7800 ||
          u_platform == PLATFORM_MEGA_DRIVE ||
          u_platform == PLATFORM_MEGA_DRIVE_32X ||
          u_platform == PLATFORM_SEGA_SATURN);
}

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB)
    return getTexel(u_passOutputYUV, u_passOutputYUVSize, v_texCoord);

  vec3 yuv;

  if (useLinearFilter() && SignalType == SIGNAL_COMPOSITE)
    yuv = texture(u_passOutputYUV, v_texCoord).xyz;
  else
    yuv = getTexel(u_passOutputYUV, u_passOutputYUVSize, v_texCoord).xyz;

  vec2 colorburst = texture(u_passOutputColorburst, originalTexCoord).xy;

  if (SignalType == SIGNAL_COMPOSITE) {
    float signal = dot(yuv, vec3(1.0, colorburst));

    return vec4(signal, 0.0, 0.0, 0.0);
  }

  if (SignalType == SIGNAL_SVIDEO) {
    float luma = yuv.x;
    float chroma = dot(yuv.yz, colorburst);

    return vec4(luma, chroma, 0.0, 0.0);
  }
}