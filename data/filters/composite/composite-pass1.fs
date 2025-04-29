// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

uniform float Gamma;   // 1.0
uniform int Mode;
uniform bool SimulateCrosstalk;
uniform bool PAL;

#define PI 3.14159265

#define MODE_ATARI 1
#define MODE_SEGA_8BIT 2
#define MODE_MEGA_DRIVE 3
#define MODE_SEGA_SATURN 4
#define MODE_NES 5
#define MODE_SUPER_NES 6
#define MODE_OTHER 7

#define ARTIFACTING 0.5

#define PAL_PHASE_ERROR (PI / 8.0)

const mat3 yiq_mat = mat3(
  0.2989,  0.5870,  0.1140,
  0.5959, -0.2744, -0.3216,
  0.2115, -0.5229,  0.3114
);

vec3 rgb2yiq(vec3 rgb) {
  return rgb * yiq_mat;
}

vec3 rotate_hue(vec3 yuv, float angle) {
  mat3 rotate_mat = mat3(
    1.0,  0.0,        0.0,
    0.0, -sin(angle), cos(angle),
    0.0,  cos(angle), sin(angle)
  );

  return yuv * rotate_mat;
}

float get_mod_phase(vec2 uv, float auto_res) {
  vec2 pix_no = uv * u_originalSize.xy * vec2(auto_res, 1.0);

  float field, line;

  if (u_originalSize.y > 360.0) {
    // Switch field and restart line count for the bottom half when interlaced
    if (uv.y > 0.5) {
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

  line = floor(line + 0.25);

  float chroma_mod_freq, chroma_phase;

  if (Mode == MODE_ATARI) {
    chroma_mod_freq = PI;
    chroma_phase = 0.0;
  } else if (Mode == MODE_SEGA_8BIT) {
    if (PAL) {
      chroma_mod_freq = 5.0 * PI / 3.0;
      chroma_phase = 0.0;
    } else {
      chroma_mod_freq = 4.0 * PI / 3.0;
      chroma_phase = PI / 2.0;
    }
  } else if (Mode == MODE_MEGA_DRIVE) {
    if (u_originalSize.x > 288.0) {
      // 320px mode
      if (PAL) {
        chroma_mod_freq = 16.0 * PI / 12.0;
        chroma_phase = 13.0 * PI / 12.0;
      } else {
        chroma_mod_freq = 16.0 * PI / 15.0;
        chroma_phase = 13.0 * PI / 15.0;
      }
    } else {
      // 256px mode
      if (PAL) {
        chroma_mod_freq = 5.0 * PI / 3.0;
        chroma_phase = 0.0;
      } else {
        chroma_mod_freq = 4.0 * PI / 3.0;
        chroma_phase = 0.0;
      }
    }
  } else if (Mode == MODE_SEGA_SATURN) {
    if (PAL)
      chroma_mod_freq = 16.0 * PI / 12.0;
    else
      chroma_mod_freq = 16.0 * PI / 15.0;
    chroma_phase = PI * mod(line + field, 2.0);
  } else if (Mode == MODE_NES) {
    if (PAL) {
      chroma_mod_freq = 5.0 * PI / 3.0;
      chroma_phase = PI / 3.0 * mod(line, 6.0);
    } else {
      chroma_mod_freq = 4.0 * PI / 3.0;
      chroma_phase = 2.0 * PI / 3.0 * mod(line + field, 3.0);
    }
  } else if (Mode == MODE_SUPER_NES) {
    if (PAL) {
      chroma_mod_freq = 5.0 * PI / 3.0;
      chroma_phase = PI / 3.0 * mod(line, 6.0);
    } else {
      chroma_mod_freq = 4.0 * PI / 3.0;
      chroma_phase = 2.0 * PI / 3.0 * mod(line, 3.0);
    }
  } else { // PC Engine, Nintendo 64, PlayStation
    if (PAL) {
      chroma_mod_freq = 5.0 * PI / 3.0;
      chroma_phase = PI / 2.0 * mod(line + field, 4.0);
    } else {
      chroma_mod_freq = 4.0 * PI / 3.0;
      chroma_phase = PI * mod(line + field, 2.0);
    }
  }

  return chroma_phase + pix_no.x * chroma_mod_freq;
}

float alternate_phase(vec2 uv, float phase) {
  float y = uv.y * u_originalSize.y;
  float field, line;

  if (u_originalSize.y > 360.0) {
    // Switch field and restart line count for the bottom half when interlaced
    if (uv.y > 0.5) {
      field = u_phase == 1 ? 0.0 : 1.0;
      line = y - u_originalSize.y * 0.5;
    } else {
      field = float(u_phase);
      line = y;
    }
  } else {
    field = float(u_phase);
    line = y;
  }

  line = floor(line + 0.25);

  if (Mode == MODE_SEGA_SATURN || Mode == MODE_OTHER)
    return phase + PAL_PHASE_ERROR + PI * mod(line + field, 2.0);
  else
    return phase + PAL_PHASE_ERROR + PI * mod(line, 2.0);
}

vec3 get_color(vec2 uv, float auto_res) {
  vec3 rgb = texture(u_source, uv).rgb;
  rgb = pow(rgb, vec3(Gamma));

  vec3 col = rgb2yiq(rgb);

  if (PAL)
    col = rotate_hue(col, 33.0 * PI / 180.0);

  float phase1, phase2;
  phase1 = phase2 = get_mod_phase(uv, auto_res);

  if (PAL)
    phase2 = alternate_phase(uv, phase2);

  float i_mod = cos(phase1);
  float q_mod = sin(phase2);

  float chroma_factor;

  if (SimulateCrosstalk)
    chroma_factor = ARTIFACTING;
  else
    chroma_factor = 1.0;

  float signal = col.x + dot(col.yz, vec2(i_mod, q_mod) / chroma_factor);

  if (!SimulateCrosstalk)
    col.x = signal;

  col.yz = signal * vec2(i_mod, q_mod) * chroma_factor * 2.0;

  return col;
}

vec4 hs_main() {
  float auto_res;

  if (u_originalSize.x < 200.0 && Mode != MODE_SUPER_NES)
    auto_res = 2.0;
  else if (u_originalSize.x > 450.0)
    auto_res = 0.5;
  else
    auto_res = 1.0;

  vec3 col = get_color(v_texCoord, auto_res);

  if (PAL) {
    // Delay-line technique - remove Hanover bars by averaging chroma from
    // the current line and the one above, at the cost of reduced vertical
    // color resolution
    vec3 col2 = get_color(v_texCoord - vec2(0.0, u_sourceSize.w), auto_res);
    col.yz = mix(col.yz, col2.yz, 0.5);
  }

  return vec4(col, 0.0);
}