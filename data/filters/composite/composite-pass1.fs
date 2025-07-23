// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

uniform int SignalType;
uniform float Brightness;
uniform float Saturation;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_COMPONENT 2

in vec2 originalTexCoord;

vec4 hs_main() {
  vec3 yuv = texture(u_passOutputLowpass, v_texCoord).xyz;

  if (SignalType == SIGNAL_COMPONENT)
    return vec4(yuv, 0.0);

  vec4 colorburst = texture(u_passOutputColorburst, originalTexCoord);
  vec2 encodeChromaMod = colorburst.xy;
  vec2 decodeChromaMod = colorburst.zw;

  if (SignalType == SIGNAL_COMPOSITE) {
    float signal = dot(yuv, vec3(1.0, encodeChromaMod));

    return vec4(signal, signal, decodeChromaMod);
  }

  if (SignalType == SIGNAL_SVIDEO) {
    float luma = yuv.x;
    float chroma = dot(yuv.yz, encodeChromaMod);

    return vec4(luma, chroma, decodeChromaMod);
  }
}