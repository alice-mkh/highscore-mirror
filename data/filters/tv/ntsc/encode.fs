// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

uniform int SignalType;
uniform float Brightness;
uniform float Saturation;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_RGB 2

in vec2 originalTexCoord;

vec4 getTexel(sampler2D tex, vec4 size, vec2 uv) {
  uv.x = (floor(uv.x * size.x) + 0.5) * size.z;

  return texture(tex, uv);
}

bool reduceArtifacting() {
  return u_platform == PLATFORM_ATARI_7800 ||
         u_platform == PLATFORM_SUPER_NES ||
         u_platform == PLATFORM_MEGA_DRIVE ||
         u_platform == PLATFORM_MEGA_DRIVE_32X ||
         u_platform == PLATFORM_PC_ENGINE ||
         u_platform == PLATFORM_SEGA_SATURN;
}

vec4 hs_main() {
  vec3 yuv;

  if (SignalType == SIGNAL_COMPOSITE && reduceArtifacting())
    yuv = texture(u_passOutputYUV, v_texCoord).xyz;
  else
    yuv = getTexel(u_passOutputYUV, u_passOutputYUVSize, v_texCoord).xyz;

  if (SignalType == SIGNAL_RGB)
    return vec4(yuv, 0.0);

  vec4 colorburst = texture(u_passOutputColorburst, originalTexCoord);
  vec2 encodeChromaMod = colorburst.xy;
  vec2 decodeChromaMod = colorburst.zw;

  if (SignalType == SIGNAL_COMPOSITE) {
    float signal = dot(yuv, vec3(1.0, encodeChromaMod));

    return vec4(signal, signal * decodeChromaMod * 2.0, 0.0);
  }

  if (SignalType == SIGNAL_SVIDEO) {
    float luma = yuv.x;
    float chroma = dot(yuv.yz, encodeChromaMod);

    return vec4(luma, chroma * decodeChromaMod * 2.0, 0.0);
  }
}