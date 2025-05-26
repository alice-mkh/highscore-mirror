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

vec3 get_yuv(vec2 uv) {
  vec3 rgb = texture(u_source, uv).rgb;
  vec3 yuv = rgb2yiq(rgb);

  if (PAL)
    yuv = rotate_hue(yuv, 33.0 * PI / 180.0);

  return yuv;
}

vec3 get_signal(vec2 uv) {
  vec3 col = get_yuv(uv);
  float mod_phase = get_mod_phase(uv);

  // Atari 7800's 320 mode is weird and it still outputs 160 pixels, but can
  // toggle luma in the middle. If one half of the pixel is black, we still need
  // to have the same chroma as in the other pixel for it. So, we take both
  // pixels and adjust the colors based on that. We also change the phase a bit
  // as it is different in this case. This is important so that artifact colors
  // look correct, notably in Tower Toppler. For example, the first tower should
  // be grey and without this we'll get green; the second tower should be orange
  // and we'd get greenish brown, etc. Meanwhile, white stripes (Broken Path
  // tower) is supposed to be green+magenta, not orange+blue, so we only do the
  // shift when we actually have chroma.
  // References for how it should look like:
  // - https://www.youtube.com/watch?v=qHfC0gwkW4k
  // - https://www.youtube.com/watch?v=VhROjEIFWd0
  // - https://www.atari7800.org/screenshots/Tower_Topplerscreen.htm
  if (Mode == MODE_ATARI_7800) {
    float column1 = floor(uv.x * u_sourceSize.x / 2.0) * 2.0 + 0.5;
    float column2 = column1 + 1.0;

    vec3 col1 = get_yuv(vec2(column1 * u_sourceSize.z, uv.y));
    vec3 col2 = get_yuv(vec2(column2 * u_sourceSize.z, uv.y));

    bool has_luma1 = col1.x > 0.05;
    bool has_luma2 = col2.x > 0.05;

    if (has_luma1 && !has_luma2)
      col.yz = col1.yz;
    else if (has_luma2 && !has_luma1)
      col.yz = col2.yz;

    if (abs(col.y) > 0.05 || abs(col.z) > 0.05)
      mod_phase += PI / 3.0;
  }

  float mod_phase2;

  if (PAL)
    mod_phase2 = alternate_phase(uv, mod_phase);
  else
    mod_phase2 = mod_phase;

  vec2 c_mod = vec2(cos(mod_phase), sin(mod_phase2));
  float signal = dot(col, vec3(1.0, c_mod));

  return vec3(signal, c_mod);
}

vec3 get_color(vec2 uv) {
  vec3 signal = get_signal(uv);

  return signal.x * vec3(1.0, signal.yz * 2.0);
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