// NTSC-Adaptive
// based on Themaister's NTSC shader

uniform float Artifacting;
uniform float Fringing;

vec4 hs_main() {
  vec3 colorburst = texture(u_passOutputColorburst, v_texCoord).xyz;
  vec3 yiq = texture(u_passOutputYIQ, v_texCoord).xyz;

  mat3 mix_mat = mat3(
    1.0, Fringing, Fringing,
    Artifacting, 2.0, 0.0,
    Artifacting, 0.0, 2.0
  );

  float i_mod = colorburst.y;
  float q_mod = colorburst.z;

  yiq.yz *= vec2(i_mod, q_mod); // Modulate.
  yiq *= mix_mat; // Cross-talk.
  yiq.yz *= vec2(i_mod, q_mod); // Demodulate.

  return vec4(yiq, 0.0);
}