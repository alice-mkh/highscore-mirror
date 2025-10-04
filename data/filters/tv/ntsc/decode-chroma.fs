// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

#include "defs.inc"
#include "scale.inc"

#define KERNEL_SIZE 16

in float chromaFilter[KERNEL_SIZE + 1];

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB)
    return texture(u_source, v_texCoord);

  vec2 dx = vec2(u_sourceSize.z, 0.0) * getTapSpacing();
  vec2 chroma = vec2(0.0);
  float sum = 0.0;

  for (int i = 0; i < KERNEL_SIZE; i++) {
    float f = chromaFilter[i];
    vec2 offset = float(i - KERNEL_SIZE) * dx;

    vec4 tex1 = texture(u_source, v_texCoord + offset);
    vec4 tex2 = texture(u_source, v_texCoord - offset);

    vec2 tex = tex1.yz + tex2.yz;

    chroma += tex * f;
    sum += f * 2.0;
  }

  vec4 tex = texture(u_source, v_texCoord);
  float f = chromaFilter[KERNEL_SIZE];
  chroma += tex.yz * f;
  sum += f;

  chroma /= sum;

  return vec4(tex.x, chroma, 0.0);
}