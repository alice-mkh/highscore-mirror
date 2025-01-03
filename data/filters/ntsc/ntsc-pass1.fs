// NTSC-Adaptive
// based on Themaister's NTSC shader

uniform float Scale;   // 1.0, goes from 0.2 to 2.5
uniform float Gamma;   // 1.0
uniform int Mode;
uniform float Rainbow; // 0.0, goes from -1.0 to 1.0
uniform int Taps;      // 32, goes from 6 to 32
uniform bool MergeFields;
uniform float MergeFieldsStrength;

#define PI 3.14159265

#define MODE_ATARI 1
#define MODE_SEGA 2
#define MODE_NINTENDO 3
#define MODE_PC_ENGINE 4
#define MODE_PLAYSTATION 5
#define MODE_4PHASE 6

in mat3 mix_mat;
in float auto_res;
in vec2 pix_no;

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

  vec2 dx = vec2(u_originalSize.z/auto_res, 0.0);
  vec3 c1 = texture(u_source, v_texCoord - dx).rgb;
  vec3 c2 = texture(u_source, v_texCoord + dx).rgb;

  float chroma_mod_freq;

  if (Mode == MODE_ATARI)
    chroma_mod_freq = PI / 4.0 * auto_res;
  else if (Mode == MODE_SEGA)
    chroma_mod_freq = 4.0 * PI / 15.0 * 320.0 / u_originalSize.x;
  else
    chroma_mod_freq = PI / 3.0;

  if (Mode == MODE_4PHASE) {
    float mix01 = min(5.0*abs(c1.x-c2.x),1.0);
    c1.x = pow(c1.x, Gamma);
    c2.x = pow(c2.x, Gamma);
    yiq.x = mix(min(0.5*(yiq.x + max(c1.x,c2.x)), max(yiq.x , min(c1.x,c2.x))), yiq.x, mix01);
  }

   vec3 yiq2 = yiq;
   vec3 yiqs = yiq;
   vec3 yiqz = yiq;

  if (MergeFields) {
    float chroma_phase2;
    if (Mode == MODE_ATARI)
      chroma_phase2 = 0.0;
    else if (Mode == MODE_SEGA)
      chroma_phase2 = (320.0 - u_originalSize.x) / 2.0 * chroma_mod_freq;
    else if (Mode == MODE_PC_ENGINE)
      chroma_phase2 = PI * mod(pix_no.y, 2.0);
    else if (Mode == MODE_PLAYSTATION)
      chroma_phase2 = PI * (mod(pix_no.y, 2.0) + mod(float(u_phase + 1), 2.));
    else
      chroma_phase2 = 0.6667 * PI * (mod(pix_no.y, 3.0) + mod(float(u_phase + 1), 2.));

    float mod_phase2 = chroma_phase2 + pix_no.x * chroma_mod_freq * tap_compensate;
    float i_mod2 = cos(mod_phase2);
    float q_mod2 = sin(mod_phase2);
    yiq2.yz *= vec2(i_mod2, q_mod2); // Modulate.
    yiq2 *= mix_mat; // Cross-talk.
    yiq2.yz *= vec2(i_mod2, q_mod2); // Demodulate.

    if (res > 1.025) {
      mod_phase2 = chroma_phase2 + pix_no.x * chroma_mod_freq * res * tap_compensate;
      i_mod2 = cos(mod_phase2);
      q_mod2 = sin(mod_phase2);
      yiqs.yz *= vec2(i_mod2, q_mod2); // Modulate.
      yiq2.x = dot(yiqs, mix_mat[0]);  // Cross-talk.
    }
  }

  float chroma_phase;
  if (Mode == MODE_ATARI)
    chroma_phase = 0.0;
  else if (Mode == MODE_SEGA)
    chroma_phase = (320.0 - u_originalSize.x) / 2.0 * chroma_mod_freq;
  else if (Mode == MODE_PC_ENGINE)
    chroma_phase = PI * mod(pix_no.y, 2.0);
  else if (Mode == MODE_PLAYSTATION)
    chroma_phase = PI * (mod(pix_no.y, 2.0) + float(u_phase));
  else
    chroma_phase = 0.6667 * PI * (mod(pix_no.y, 3.0) + float(u_phase));

  float mod_phase = chroma_phase + pix_no.x * chroma_mod_freq * tap_compensate;

  float i_mod = cos(mod_phase);
  float q_mod = sin(mod_phase);

  yiq.yz *= vec2(i_mod, q_mod); // Modulate.
  yiq *= mix_mat; // Cross-talk.
  yiq.yz *= vec2(i_mod, q_mod); // Demodulate.

  if (res > 1.025) {
    mod_phase = chroma_phase + pix_no.x * chroma_mod_freq * res * tap_compensate;
    i_mod = cos(mod_phase);
    q_mod = sin(mod_phase);
    yiqz.yz *= vec2(i_mod, q_mod); // Modulate.
    yiq.x = dot(yiqz, mix_mat[0]); // Cross-talk.
  }

  if (Mode == MODE_4PHASE)
    yiq.x = lum; yiq2.x = lum;

  yiq = MergeFields ? mix(yiq, yiq2, MergeFieldsStrength * 0.5) : yiq;

  return vec4(yiq, lum);
}