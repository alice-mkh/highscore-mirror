// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

uniform int SignalType;
uniform float Saturation;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_COMPONENT 2

#define KERNEL_SIZE 16

in float lumaFilter[KERNEL_SIZE + 1];

const mat3 yiq2rgb_mat = mat3(
  1.0, 0.956, 0.6210,
  1.0, -0.2720, -0.6474,
  1.0, -1.1060, 1.7046
);

vec3 yiq2rgb(vec3 yiq) {
  return yiq * yiq2rgb_mat;
}

vec3 rotate_hue(vec3 yuv, float angle) {
  mat3 rotate_mat = mat3(
    1.0,  0.0,        0.0,
    0.0, -sin(angle), cos(angle),
    0.0,  cos(angle), sin(angle)
  );

  return yuv * rotate_mat;
}

vec4 hs_main() {
  vec2 dx = vec2(u_sourceSize.z * 2.0, 0.0);
  vec3 signal = vec3(0.0);
  float sum = 0.0;

  for (int i = 0; i < KERNEL_SIZE; i++) {
    float filter = lumaFilter[i];
    vec2 offset = float(i - KERNEL_SIZE) * dx;

    vec3 tex = texture(u_source, v_texCoord + offset).xyz +
               texture(u_source, v_texCoord - offset).xyz;

    if (SignalType == SIGNAL_COMPONENT)
      signal += tex * filter;
    else
      signal.x += tex.x * filter;

    sum += filter * 2.0;
  }

  vec4 tex = texture(u_source, v_texCoord);
  float filter = lumaFilter[KERNEL_SIZE];

  if (SignalType == SIGNAL_COMPONENT)
    signal += tex.xyz * filter;
  else
    signal.x += tex.x * filter;

  sum += filter;

  signal /= sum;

  vec3 yuv;

  if (SignalType == SIGNAL_COMPONENT)
    yuv = signal * vec3(1.0, vec2(Saturation));
  else
    yuv = vec3(signal.x, tex.yz * vec2(Saturation));

  return vec4(yuv, 0.0);
}