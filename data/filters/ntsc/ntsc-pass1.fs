// NTSC-Adaptive
// based on Themaister's NTSC shader

uniform float Scale;   // 1.0, goes from 0.2 to 2.5
uniform float Gamma;   // 1.0
uniform float Rainbow; // 0.0, goes from -1.0 to 1.0
uniform int Taps;      // 32, goes from 6 to 32
uniform float MergeFieldsStrength;

#define PI 3.14159265

in mat3 mix_mat;
in float auto_res;
in vec2 pix_no;
in float effective_phase;
in float chroma_mod_freq;
in float merge_fields;

const mat3 yiq_mat = mat3(
  0.2989, 0.5870, 0.1140,
  0.5959, -0.2744, -0.3216,
  0.2115, -0.5229, 0.3114
);

vec3 rgb2yiq(vec3 col) {
  return col * yiq_mat;
}

float get_luma(vec3 c) {
  return dot(c, vec3(0.2989, 0.5870, 0.1140));
}

vec4 hs_main() {
  float res = Scale * auto_res;
  float tap_compensate = 1.0 + step(float(Taps), 15.5);

  vec3 col = texture(u_source, v_texCoord).rgb;

  vec3 yiq = rgb2yiq(col);
  float c3 = yiq.x;
  yiq.x = pow(yiq.x, Gamma);
  float lum = yiq.x;

  float mix02 = 0.0;
  float mix03 = 0.0;
  vec2 dx = vec2(u_originalSize.z/auto_res, 0.0);
  vec3 c1 = texture(u_source, v_texCoord - dx).rgb;
  vec3 c2 = texture(u_source, v_texCoord + dx).rgb;

  if (abs(Rainbow) > 0.025) {
    vec2 dy = vec2(0.0, u_originalSize.w);
    vec3 c4 = texture(u_source, v_texCoord + dy).rgb;
    vec3 c5 = texture(u_source, v_texCoord + dx +dy).rgb;
    vec3 c6 = texture(u_source, v_texCoord + dx +dx).rgb;
    vec3 c7 = texture(u_source, v_texCoord + 3.0*dx).rgb;

    c1.x = get_luma(c1);
    c2.x = get_luma(c2);
    c4.x = get_luma(c4);
    c5.x = get_luma(c5);
    c6.x = get_luma(c6);
    c7.x = get_luma(c7);

    float mix00 = min(5.0*min(min(abs(c3-c1.x),abs(c3-c2.x)),min(abs(c2.x-c6.x),abs(c6.x-c7.x))),1.0);
    float bar1  = 1.0 - min(7.0*min(max(max(c3,c4.x)-0.15,0.0), max(max(c2.x,c5.x)-0.15,0.0)),1.0);
    float bar2  = step(abs(c1.x-c2.x)+abs(c3-c6.x)+abs(c2.x-c7.x), 0.325);
    mix02 = bar1 * bar2 * mix00 * (1.0 - min(10.0*min(abs(c3-c4.x), abs(c2.x-c5.x)),1.0));
    mix02 = mix02*Rainbow;
  }

  if (effective_phase > 3.5) {
    float mix01 = min(5.0*abs(c1.x-c2.x),1.0);
    c1.x = pow(c1.x, Gamma);
    c2.x = pow(c2.x, Gamma);
    yiq.x = mix(min(0.5*(yiq.x + max(c1.x,c2.x)), max(yiq.x , min(c1.x,c2.x))), yiq.x, mix01);
  }

   vec3 yiq2 = yiq;
   vec3 yiqs = yiq;
   vec3 yiqz = yiq;

   float mod1 = 2.0;
   float mod2 = 3.0;

  if (merge_fields > 0.5) {
    float chroma_phase2;
    if (effective_phase < 1.5)
      chroma_phase2 = PI * mod(float(u_phase + 1), 2.);
    else if (effective_phase < 2.5)
      chroma_phase2 = PI * (mod(pix_no.y, mod1) + mod(float(u_phase + 1), 2.));
    else
      chroma_phase2 = 0.6667 * PI * (mod(pix_no.y, mod2) + mod(float(u_phase + 1), 2.));

    float mod_phase2 = chroma_phase2 * (1.0-mix02) + pix_no.x * chroma_mod_freq * tap_compensate;
    float i_mod2 = cos(mod_phase2);
    float q_mod2 = sin(mod_phase2);
    yiq2.yz *= vec2(i_mod2, q_mod2); // Modulate.
    yiq2 *= mix_mat; // Cross-talk.
    yiq2.yz *= vec2(i_mod2, q_mod2); // Demodulate.

    if (res > 1.025) {
      mod_phase2 = chroma_phase2 * (1.0-mix02) + pix_no.x * chroma_mod_freq * res * tap_compensate;
      i_mod2 = cos(mod_phase2);
      q_mod2 = sin(mod_phase2);
      yiqs.yz *= vec2(i_mod2, q_mod2); // Modulate.
      yiq2.x = dot(yiqs, mix_mat[0]);  // Cross-talk.
    }
  }

  float chroma_phase;
  if (effective_phase < 1.5)
    chroma_phase = PI * float(u_phase);
  else if (effective_phase < 2.5)
    chroma_phase = PI * (mod(pix_no.y, mod1) + float(u_phase));
  else
    chroma_phase = 0.6667 * PI * (mod(pix_no.y, mod2) + float(u_phase));

  float mod_phase = chroma_phase * (1.0-mix02) + pix_no.x * chroma_mod_freq * tap_compensate;

  float i_mod = cos(mod_phase);
  float q_mod = sin(mod_phase);

  yiq.yz *= vec2(i_mod, q_mod); // Modulate.
  yiq *= mix_mat; // Cross-talk.
  yiq.yz *= vec2(i_mod, q_mod); // Demodulate.

  if (res > 1.025) {
    mod_phase = chroma_phase * (1.0-mix02) + pix_no.x * chroma_mod_freq * res * tap_compensate;
    i_mod = cos(mod_phase);
    q_mod = sin(mod_phase);
    yiqz.yz *= vec2(i_mod, q_mod); // Modulate.
    yiq.x = dot(yiqz, mix_mat[0]); // Cross-talk.
  }

  if (effective_phase > 3.5)
    yiq.x = lum; yiq2.x = lum;

  yiq = (merge_fields < 0.5) ? yiq : mix(yiq, yiq2, MergeFieldsStrength * 0.5);

  return vec4(yiq, lum);
}