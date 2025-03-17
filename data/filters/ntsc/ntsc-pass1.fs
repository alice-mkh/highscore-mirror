// NTSC-Adaptive
// based on Themaister's NTSC shader

uniform float Gamma;   // 1.0
uniform int Mode;
uniform bool CombFilter;

#define PI 3.14159265

#define MODE_ATARI 1
#define MODE_SEGA_8BIT 2
#define MODE_MEGA_DRIVE 3
#define MODE_SEGA_SATURN 4
#define MODE_NES 5
#define MODE_SUPER_NES 6
#define MODE_OTHER 7

#define ARTIFACTING 0.5
#define FRINGING 0.5

in float auto_res;

const mat3 yiq_mat = mat3(
  0.2989, 0.5870, 0.1140,
  0.5959, -0.2744, -0.3216,
  0.2115, -0.5229, 0.3114
);

vec3 rgb2yiq(vec3 col) {
  return col * yiq_mat;
}

float get_mod_phase(vec2 uv) {
  float res = min(auto_res, 1.0);
  vec2 scale = u_outputSize.xy * u_sourceSize.zw;

  vec2 pix_no = uv * u_originalSize.xy * vec2(res, 1.0) * scale;

  float field, line;

  if (u_originalSize.y > 360.0) {
    // Switch field and restart line count for the bottom half when interlaced
    if (v_texCoord.y > 0.5) {
      field = u_phase == 1 ? 0.0 : 1.0;
      line = pix_no.y - u_originalSize.y * 0.5;
    } else {
      field = float(u_phase);
      line = pix_no.y;
    }
  } else {
    field = float(u_phase);
    line = pix_no.y;
  }

  float chroma_mod_freq, chroma_phase;

  if (Mode == MODE_ATARI) {
    chroma_mod_freq = PI / 4.0;
    chroma_phase = 0.0;
  } else if (Mode == MODE_SEGA_8BIT) {
    chroma_mod_freq = PI / 3.0;
    chroma_phase = PI / 2.0;
  } else if (Mode == MODE_MEGA_DRIVE) {
    if (u_originalSize.x > 288.0) {
      // 320px mode
      chroma_mod_freq = 4.0 * PI / 15.0;
      chroma_phase = 13.0 * PI / 15.0;
    } else {
      // 256px mode
      chroma_mod_freq = PI / 3.0;
      chroma_phase = 0.0;
    }
  } else if (Mode == MODE_SEGA_SATURN) {
    chroma_mod_freq = 4.0 * PI / 15.0;
    chroma_phase = PI * mod(line + field, 2.0);
  } else if (Mode == MODE_NES) {
    chroma_mod_freq = PI / 3.0;
    chroma_phase = 2.0 * PI / 3.0 * mod(line + field, 3.0);
  } else if (Mode == MODE_SUPER_NES) {
    chroma_mod_freq = PI / 3.0;
    chroma_phase = 2.0 * PI / 3.0 * mod(line, 3.0);
  } else { // PC Engine, Nintendo 64, PlayStation
    chroma_mod_freq = PI / 3.0;
    chroma_phase = PI * mod(line + field, 2.0);
  }

  return chroma_phase + pix_no.x * chroma_mod_freq;
}

vec4 hs_main() {
  vec3 rgb = texture(u_source, v_texCoord).rgb;

  rgb = pow(rgb, vec3(Gamma));
  vec3 yiq = rgb2yiq(rgb);

  float lum = yiq.x;

  float mod_phase = get_mod_phase(v_texCoord);
  float i_mod = cos(mod_phase);
  float q_mod = sin(mod_phase);

  if (Mode == MODE_ATARI || Mode == MODE_MEGA_DRIVE || Mode == MODE_SEGA_SATURN) {
    // Simulate cross-talk for these platforms as we need fine-grained control
    // over artifacting and fringing
    yiq.yz *= vec2(i_mod, q_mod);
    yiq *= mat3(
      1.0, FRINGING, FRINGING,
      ARTIFACTING, 1.0, 0.0,
      ARTIFACTING, 0.0, 1.0
    );
    yiq.yz *= vec2(i_mod, q_mod);
  } else {
    // Directly encode and decode composite signal otherwise
    float signal = dot(yiq, vec3(1.0, i_mod, q_mod));
    float luma, chroma;

    if (CombFilter) {
      vec2 uv2 = v_texCoord - u_sourceSize.zw * vec2(0.0, 1.0);
      vec2 uv3 = v_texCoord + u_sourceSize.zw * vec2(0.0, 1.0);

      vec3 rgb2 = texture(u_source, uv2).rgb;
      rgb2 = pow(rgb2, vec3(Gamma));
      vec3 yiq2 = rgb2yiq(rgb2);
      float mod_phase2 = get_mod_phase(uv2);
      float signal2 = dot(yiq2, vec3(1.0, cos(mod_phase2), sin(mod_phase2)));

      vec3 rgb3 = texture(u_source, uv3).rgb;
      rgb3 = pow(rgb3, vec3(Gamma));
      vec3 yiq3 = rgb2yiq(rgb3);
      float mod_phase3 = get_mod_phase(uv3);
      float signal3 = dot(yiq3, vec3(1.0, cos(mod_phase3), sin(mod_phase3)));

      luma   = signal * 0.5 + signal2 * 0.25 + signal3 * 0.25;
      chroma = signal * 0.5 - signal2 * 0.25 - signal3 * 0.25;
    } else {
      luma = chroma = signal;
    }

    yiq = vec3(luma, chroma * vec2(i_mod, q_mod));
  }

  yiq.yz *= 2.0;

  return vec4(yiq, lum);
}