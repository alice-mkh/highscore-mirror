uniform int SignalType;
uniform float Brightness;
uniform float Contrast;
uniform float Saturation;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_COMPONENT 2
#define SIGNAL_RGB 3

#define PI 3.14159265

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
  vec3 rgb;

  if (SignalType == SIGNAL_RGB) {
    rgb = texture(u_source, v_texCoord).xyz;
  } else {
    vec3 yuv = texture(u_source, v_texCoord).xyz;

    yuv.yz *= Saturation;

    if (u_region == REGION_PAL || SignalType == SIGNAL_COMPONENT)
      yuv = rotate_hue(yuv, 33.0 * PI / 180.0);

    rgb = yiq2rgb(yuv);
  }

  float brightness = (Brightness - 1.0) * 0.25;
  float contrast = 1.0 + (Contrast - 1.0) * 0.25;

  rgb = rgb * contrast + brightness;
  rgb = clamp(rgb, 0.0, 1.0);

  rgb = pow(rgb, vec3(2.4 / 2.2));
  rgb = clamp(rgb, 0.0, 1.0);

  return vec4(rgb, 0.0);
}