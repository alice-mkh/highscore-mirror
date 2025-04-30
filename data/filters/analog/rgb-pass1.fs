// NTSC-Adaptive
// based on Themaister's NTSC shader

// Modified to emulate RGB signal

uniform float Gamma;   // 1.0

vec4 hs_main() {
  vec3 rgb = texture(u_source, v_texCoord).rgb;
  rgb = pow(rgb, vec3(Gamma));

  return vec4(rgb, 0.0);
}