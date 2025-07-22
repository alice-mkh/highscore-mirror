// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

uniform int SignalType;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_COMPONENT 2

#define PI 3.14159265

#define KERNEL_SIZE 16

in float lumaFilter[KERNEL_SIZE + 1];
in float chromaFilter[KERNEL_SIZE + 1];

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
  vec3 sum = vec3(0.0);

  for (int i = 0; i < KERNEL_SIZE; i++) {
    vec3 filters = vec3(lumaFilter[i], vec2(chromaFilter[i]));
    vec2 offset = float(i - KERNEL_SIZE) * dx;

    vec3 tex = texture(u_source, v_texCoord + offset).xyz +
               texture(u_source, v_texCoord - offset).xyz;

    signal += tex * filters;
    sum += filters * 2.0;
  }

  vec3 filters = vec3(lumaFilter[KERNEL_SIZE], vec2(chromaFilter[KERNEL_SIZE]));
  signal += texture(u_source, v_texCoord).xyz * filters;
  sum += filters;

  signal /= sum;

  if (u_region == REGION_PAL || SignalType == SIGNAL_COMPONENT)
    signal = rotate_hue(signal, 33.0 * PI / 180.0);

  vec3 rgb = yiq2rgb(signal);
  rgb = clamp(rgb, 0.0, 1.0);

  return vec4(rgb, 1.0);
}