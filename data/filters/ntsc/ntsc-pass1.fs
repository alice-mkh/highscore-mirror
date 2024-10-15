uniform float Saturation;  // 1.0
uniform float Brightness;  // 1.0
uniform float Artifacting; // 1.0 for composite, 0.0 for S-Video
uniform float Fringing;    // 1.0 for composite, 0.0 for S-Video
uniform int Phases;        // 3 (256px, Nintendo consoles) or 2 (320px, everything else)

#define PI 3.14159265

#pragma format R8G8B8A8_SRGB

_IN_ vec2 pix_no;

const mat3 yiq_mat = mat3(
  0.2989, 0.5870, 0.1140,
  0.5959, -0.2744, -0.3216,
  0.2115, -0.5229, 0.3114
);

vec3 rgb2yiq(vec3 col) {
  return col * yiq_mat;
}

vec4 hs_main() {
  mat3 mix_mat = mat3(
    Brightness, Fringing, Fringing,
    Artifacting, 2.0 * Saturation, 0.0,
    Artifacting, 0.0, 2.0 * Saturation
  );

  vec3 col = hs_texture(v_texCoord).rgb;
  vec3 yiq = rgb2yiq(col);

  float chroma_phase, chroma_mod_freq;

  if (Phases == 3) {
    chroma_phase = 0.6667 * PI * (mod(pix_no.y, 3.0) + float(u_phase));
    chroma_mod_freq = PI / 3.0;
  } else {
    chroma_phase = PI * (mod(pix_no.y, 2.0) + float(u_phase));
    chroma_mod_freq = 4.0 * PI / 15.0;
  }

  float mod_phase = chroma_phase + pix_no.x * chroma_mod_freq;

  float i_mod = cos(mod_phase);
  float q_mod = sin(mod_phase);

  yiq.yz *= vec2(i_mod, q_mod); // Modulate.
  yiq *= mix_mat; // Cross-talk.
  yiq.yz *= vec2(i_mod, q_mod); // Demodulate.

  return vec4(yiq, 1.0);
}