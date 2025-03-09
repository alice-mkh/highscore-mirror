// NTSC-Adaptive
// based on Themaister's NTSC shader

uniform float Gamma;   // 1.0

const mat3 yiq_mat = mat3(
  0.2989, 0.5870, 0.1140,
  0.5959, -0.2744, -0.3216,
  0.2115, -0.5229, 0.3114
);

vec3 rgb2yiq(vec3 col) {
  return col * yiq_mat;
}

vec4 hs_main() {
  vec3 rgb = texture(u_source, v_texCoord).rgb;

  vec3 yiq = rgb2yiq(rgb);
  yiq.x = pow(yiq.x, Gamma);

  return vec4(yiq, 0.0);
}