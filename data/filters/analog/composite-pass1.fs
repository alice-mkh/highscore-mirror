// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

uniform int Mode;
uniform bool PAL;

#define PI 3.14159265

#define MODE_OTHER 0
#define MODE_ATARI_2600 1
#define MODE_ATARI_7800 2
#define MODE_SEGA_8BIT 3
#define MODE_MEGA_DRIVE 4
#define MODE_SEGA_SATURN 5
#define MODE_NES 6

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

float get_mod_phase(vec2 uv) {
  vec2 pix_no = uv * u_sourceSize.xy;
  float phase = float(u_colorburstPhase);
  float line = pix_no.y;

  // Restart line count for the bottom half when interlaced
  if (u_interlaced && uv.y > 0.5)
    line -= u_sourceSize.y * 0.5;

  line = floor(line + 0.25);

  float chroma_phase;
  float px_per_cycle;

  if (Mode == MODE_ATARI_2600) {
    px_per_cycle = 1.0;
    chroma_phase = 0.0;
  }

  else if (Mode == MODE_ATARI_7800) {
    px_per_cycle = 1.0 / 2.0;
    chroma_phase = 0.0;
  }

  else if (Mode == MODE_SEGA_8BIT) {
    if (PAL) {
      px_per_cycle = 10.0 / 12.0;
      chroma_phase = 0.0;
    } else {
      px_per_cycle = 8.0 / 12.0;
      chroma_phase = -PI / 6.0;
    }
  }

  else if (Mode == MODE_MEGA_DRIVE) {
    if (u_sourceSize.x > 288.0) {
      // 320px mode
      if (PAL) {
        px_per_cycle = 8.0 / 12.0;
        chroma_phase = 13.0 * PI / 12.0;
      } else {
        px_per_cycle = 8.0 / 15.0;
        chroma_phase = 13.0 * PI / 15.0;
      }
    } else {
      // 256px mode
      if (PAL) {
        px_per_cycle = 10.0 / 12.0;
        chroma_phase = 0.0;
      } else {
        px_per_cycle = 10.0 / 15.0;
        chroma_phase = -PI / 6.0;
      }
    }
  }

  else if (Mode == MODE_SEGA_SATURN) {
    if (PAL)
      px_per_cycle = 8.0 / 12.0;
    else
      px_per_cycle = 8.0 / 15.0;
    chroma_phase = PI * mod(line + phase, 2.0);
  }

  else if (Mode == MODE_NES) {
    // Borderless SGB results in a 160px wide image, treat it same as 256px
    float res = min(1.0, 256.0 / u_sourceSize.x);

    if (PAL) {
      px_per_cycle = 10.0 / 12.0 * res;
      chroma_phase = PI / 3.0 * mod(line + phase, 6.0);
    } else {
      px_per_cycle = 8.0 / 12.0 * res;
      chroma_phase = 2.0 * PI / 3.0 * mod(line + phase, 3.0);
    }
  }

  else { // PC Engine, Nintendo 64, PlayStation
    float res = 1.0;

    if (u_sourceSize.x > 450.0)
      res = 0.5;

    if (PAL) {
      px_per_cycle = 10.0 / 12.0 * res;
      chroma_phase = PI / 2.0 * mod(line + phase, 4.0);
    } else {
      px_per_cycle = 8.0 / 12.0 * res;
      chroma_phase = PI * mod(line + phase, 2.0);
    }
  }

  return chroma_phase + pix_no.x * px_per_cycle * 2.0 * PI;
}

float alternate_phase(vec2 uv, float vPhase) {
  float y = uv.y * u_sourceSize.y;
  float phase = float(u_colorburstPhase);
  float line = y;

  // Switch field and restart line count for the bottom half when interlaced
  if (u_interlaced && uv.y > 0.5)
    line -= u_sourceSize.y * 0.5;

  line = floor(line + 0.25);

  return vPhase + PAL_PHASE_ERROR + PI * mod(line + phase, 2.0);
}

vec3 get_color(vec2 uv) {
  vec3 rgb = texture(u_source, uv).rgb;
  vec3 col = rgb2yiq(rgb);

  if (PAL)
    col = rotate_hue(col, 33.0 * PI / 180.0);

  float phase1, phase2;
  phase1 = phase2 = get_mod_phase(uv);

  float chroma_multiplier = 1.0;

  // HACK: Atari 7800 artifact colors in Tower Toppler are weird and don't look
  // the way they should. For example, the first tower should be grey and we get
  // green; the second tower should be orange and we get greenish brown, etc.
  // Meanwhile, white stripes (such as an enemy in the first tower, or the
  // entire Broken Path tower) is supposed to be green+magenta, not orange+blue
  // like this shift would do otherwise. So, do it conditionally.
  // References for how it should look like:
  // - https://www.youtube.com/watch?v=qHfC0gwkW4k
  // - https://www.youtube.com/watch?v=VhROjEIFWd0
  // - https://www.atari7800.org/screenshots/Tower_Topplerscreen.htm
  bool tower_toppler_hack = Mode == MODE_ATARI_7800 && !PAL && (abs(col.y) > 0.1 || abs(col.z) > 0.1);

  if (tower_toppler_hack) {
    phase1 += PI / 3.0;
    phase2 += PI / 3.0;
    chroma_multiplier = 3.0;
  }

  if (PAL)
    phase2 = alternate_phase(uv, phase2);

  float i_mod = cos(phase1);
  float q_mod = sin(phase2);

  float signal = col.x + dot(col.yz, vec2(i_mod, q_mod) * chroma_multiplier);

  if (!tower_toppler_hack)
    col.x = signal;

  col.yz = signal * vec2(i_mod, q_mod) / chroma_multiplier * 2.0;

  return col;
}

vec4 hs_main() {
  vec3 col = get_color(v_texCoord);

  if (PAL) {
    // Delay-line technique - remove Hanover bars by averaging chroma from
    // the current line and the one above, at the cost of reduced vertical
    // color resolution
    vec3 col2 = get_color(v_texCoord - vec2(0.0, u_sourceSize.w));
    col.yz = mix(col.yz, col2.yz, 0.5);
  }

  return vec4(col, 0.0);
}