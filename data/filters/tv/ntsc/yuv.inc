const mat3 yiq_mat = mat3(
  0.2989,  0.5870,  0.1140,
  0.5959, -0.2744, -0.3216,
  0.2115, -0.5229,  0.3114
);

const mat3 yiq2rgb_mat = mat3(
  1.0, 0.956, 0.6210,
  1.0, -0.2720, -0.6474,
  1.0, -1.1060, 1.7046
);

vec3 rotate_hue(vec3 yuv, float angle) {
  mat3 rotate_mat = mat3(
    1.0,  0.0,        0.0,
    0.0, -sin(angle), cos(angle),
    0.0,  cos(angle), sin(angle)
  );

  return yuv * rotate_mat;
}

vec3 rgb2yuv(vec3 rgb) {
  vec3 yuv = rgb * yiq_mat;

  if (u_region == REGION_PAL)
    yuv = rotate_hue(yuv, 33.0 * PI / 180.0);

  return yuv;
}

vec3 yuv2rgb(vec3 yuv) {
  if (u_region == REGION_PAL)
    yuv = rotate_hue(yuv, 33.0 * PI / 180.0);

  return yuv * yiq2rgb_mat;
}
