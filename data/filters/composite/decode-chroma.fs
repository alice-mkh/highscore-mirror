// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

uniform int SignalType;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_COMPONENT 2

#define KERNEL_SIZE 16

in float chromaFilter[KERNEL_SIZE + 1];

vec4 hs_main() {
  if (SignalType == SIGNAL_COMPONENT)
    return texture(u_source, v_texCoord);

  vec2 dx = vec2(u_sourceSize.z * 2.0, 0.0);
  vec2 chroma = vec2(0.0);
  float sum = 0.0;

  for (int i = 0; i < KERNEL_SIZE; i++) {
    float filter = chromaFilter[i];
    vec2 offset = float(i - KERNEL_SIZE) * dx;

    vec4 tex1 = texture(u_source, v_texCoord + offset);
    vec4 tex2 = texture(u_source, v_texCoord - offset);

    vec2 tex = tex1.y * tex1.zw * 2.0 + tex2.y * tex2.zw * 2.0;

    chroma += tex * filter;
    sum += filter * 2.0;
  }

  vec4 tex = texture(u_source, v_texCoord);
  float filter = chromaFilter[KERNEL_SIZE];
  chroma += tex.y * tex.zw * 2.0 * filter;
  sum += filter;

  chroma /= sum;

  return vec4(tex.x, chroma, 0.0);
}