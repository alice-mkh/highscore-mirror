// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

uniform int Mode;

#define PI 3.14159265

#define MODE_OTHER 0
#define MODE_ATARI_2600 1
#define MODE_ATARI_7800 2
#define MODE_SEGA_8BIT 3
#define MODE_MEGA_DRIVE 4
#define MODE_SEGA_32X 5
#define MODE_SEGA_SATURN 6
#define MODE_NES 7
#define MODE_SUPER_NES 8

#define PAL_PHASE_ERROR (PI / 8.0)

float get_mod_phase(vec2 uv, vec3 yuv) {
  vec2 pix_no = uv * u_originalSize.xy;
  float phase = float(u_colorburstPhase);
  float line = pix_no.y;

  // Restart line count for the bottom half when interlaced
  if (u_interlaced && uv.y > 0.5)
    line -= u_originalSize.y * 0.5;

  line = floor(line + 0.25);

  bool PAL = (u_region == REGION_PAL);

  float chroma_phase;
  float px_per_cycle;

  if (Mode == MODE_ATARI_2600) {
    px_per_cycle = 1.0;
    chroma_phase = 0.0;
  }

  else if (Mode == MODE_ATARI_7800) {
    px_per_cycle = 1.0 / 2.0;

    // Atari 7800 changes artifact color phase between colorful and greyscale
    // stripes. Notably, in Tower Toppler the first tower should be blueish grey
    // (blue + orange artifacting), second tower is red/orange (pink + orange
    // artifacting), but the Broken Path is green even though the stripes are
    // light grey. So, we use orange/blue artifacting for color, but
    // green/magenta for grayscale. References for how it should look like:
    // - https://www.youtube.com/watch?v=qHfC0gwkW4k
    // - https://www.youtube.com/watch?v=VhROjEIFWd0
    // - https://www.atari7800.org/screenshots/Tower_Topplerscreen.htm
    if (abs(yuv.y) > 0.05 || abs(yuv.z) > 0.05)
      chroma_phase = PI / 3.0;
    else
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

  else if (Mode == MODE_MEGA_DRIVE || Mode == MODE_SEGA_32X) {
    if (u_originalSize.x > 288.0) {
      // 320px mode
      if (PAL) {
        px_per_cycle = 8.0 / 12.0;
        chroma_phase = 1.0 * PI / 12.0;
      } else {
        px_per_cycle = 8.0 / 15.0;

        if (Mode == MODE_SEGA_32X)
          chroma_phase = 13.0 * PI / 15.0;
        else
          chroma_phase = -2.0 * PI / 15.0;
      }
    } else {
      // 256px mode
      if (PAL) {
        px_per_cycle = 10.0 / 12.0;
        chroma_phase = PI;
      } else {
        px_per_cycle = 10.0 / 15.0;
        chroma_phase = 5.0 * PI / 6.0;
      }
    }

    if (mod(u_originalSize.x, 2.0) > 0.5)
      chroma_phase -= PI;
  }

  else if (Mode == MODE_SEGA_SATURN) {
    if (PAL)
      px_per_cycle = 8.0 / 12.0;
    else
      px_per_cycle = 8.0 / 15.0;
    chroma_phase = PI * mod(line + phase, 2.0);
  }

  else if (Mode == MODE_NES || Mode == MODE_SUPER_NES) {
    float res = 256.0 / u_originalSize.x;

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

    if (u_originalSize.x > 450.0)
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
  float y = uv.y * u_originalSize.y;
  float phase = float(u_colorburstPhase);
  float line = y;

  // Switch field and restart line count for the bottom half when interlaced
  if (u_interlaced && uv.y > 0.5)
    line -= u_originalSize.y * 0.5;

  line = floor(line + 0.25);

  return vPhase + PAL_PHASE_ERROR + PI * mod(line + phase, 2.0);
}

vec3 get_signal(vec2 uv) {
  vec3 yuv = texture(u_source, uv).xyz;
  float mod_phase, mod_phase2;

  mod_phase = mod_phase2 = get_mod_phase(uv, yuv);

  if (u_region == REGION_PAL)
    mod_phase2 = alternate_phase(uv, mod_phase);

  vec2 c_mod = vec2(cos(mod_phase), sin(mod_phase2));
  float signal = dot(yuv, vec3(1.0, c_mod));

  return vec3(signal, c_mod);
}

vec3 get_color(vec2 uv) {
  vec3 signal = get_signal(uv);

  return signal.x * vec3(1.0, signal.yz * 2.0);
}

vec4 hs_main() {
  vec3 col = get_color(v_texCoord);

  if (u_region == REGION_PAL) {
    // Delay-line technique - remove Hanover bars by averaging chroma from
    // the current line and the one above, at the cost of reduced vertical
    // color resolution
    vec3 col2 = get_color(v_texCoord - vec2(0.0, u_originalSize.w));
    col.yz = mix(col.yz, col2.yz, 0.5);
  }

  return vec4(col, 0.0);
}