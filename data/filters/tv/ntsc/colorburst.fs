// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

#include "defs.inc"
#include "scale.inc"

uniform float Tint;

in vec2 originalTexCoord;

float getColorburstPhase(vec2 uv, vec3 yuv) {
  vec2 pix_no = uv * u_originalSize.xy;
  float width = getNominalWidth();
  float phase = float(u_colorburstPhase);
  float line = pix_no.y;

  // Prevent rounding errors
  line *= 1.0001;

  // Restart line count for the bottom half when interlaced
  if (u_interlaced && uv.y > 0.5)
    line -= u_originalSize.y * 0.5;
  else if (!u_interlaced && u_originalSize.y > 300.0)
    line /= 2.0;

  if (u_interlaced) {
    if (u_dominantField == FIELD_ODD && uv.y > 0.5)
      phase += 0.5;
    else if (u_dominantField == FIELD_EVEN && uv.y < 0.5)
      phase -= 0.5;
  }

  line = floor(line + 0.25);

  bool PAL = (u_region == REGION_PAL);

  float chroma_phase;
  float px_per_cycle;

  if (u_platform == PLATFORM_ATARI_2600) {
    px_per_cycle = 1.0;
    chroma_phase = 0.0;
  }

  else if (u_platform == PLATFORM_ATARI_7800) {
    px_per_cycle = PAL ? 0.625 : 0.5;

    // Atari 7800 changes artifact color phase between colorful and greyscale
    // stripes. Notably, in Tower Toppler the first tower should be blueish grey
    // (blue + orange artifacting), second tower is red/orange (pink + orange
    // artifacting), but the Broken Path is green even though the stripes are
    // light grey. So, we use orange/blue artifacting for color, but
    // green/magenta for grayscale. References for how it should look like:
    // - https://www.youtube.com/watch?v=qHfC0gwkW4k
    // - https://www.youtube.com/watch?v=VhROjEIFWd0
    // - https://www.atari7800.org/screenshots/Tower_Topplerscreen.htm
    if (!PAL && (abs(yuv.y) > 0.05 || abs(yuv.z) > 0.05))
      chroma_phase = PI / 3.0;
    else
      chroma_phase = 0.0;
  }

  else if (u_platform == PLATFORM_SG1000 || u_platform == PLATFORM_MASTER_SYSTEM) {
    if (PAL) {
      px_per_cycle = 2560.0 / width / 12.0;
      chroma_phase = 0.0;
    } else {
      px_per_cycle = 2048.0 / width / 12.0;
      chroma_phase = -PI / 3.0;
    }
  }

  else if (u_platform == PLATFORM_MEGA_DRIVE || u_platform == PLATFORM_MEGA_DRIVE_32X) {
    if (PAL)
      px_per_cycle = 2560.0 / width / 12.0;
    else
      px_per_cycle = 2048.0 / width / 12.0;

    chroma_phase = PI / 2.0;
  }

  else if (u_platform == PLATFORM_SEGA_SATURN) {
    if (PAL)
      px_per_cycle = 2560.0 / width / 12.0;
    else
      px_per_cycle = 2048.0 / width / 12.0;

    chroma_phase = PI * mod(line + phase, 2.0);
  }

  else if (u_platform == PLATFORM_NES || u_platform == PLATFORM_SUPER_NES) {
    if (PAL) {
      px_per_cycle = 2560.0 / width / 12.0;
      chroma_phase = PI / 3.0 * mod(line + phase, 6.0);
    } else {
      px_per_cycle = 2048.0 / width / 12.0;
      chroma_phase = 2.0 * PI / 3.0 * mod(line + phase, 3.0);
    }
  }

  else { // PLATFORM_NINTENDO_64, PLATFORM_PC_ENGINE, PLATFORM_PLAYSTATION
    if (PAL) {
      px_per_cycle = 2560.0 / width / 12.0;
      chroma_phase = -PI / 2.0 * mod(line + phase, 4.0);
    } else {
      px_per_cycle = 2048.0 / width / 12.0;
      chroma_phase = PI / 2.0 - PI * mod(line + phase, 2.0);
    }
  }

  return chroma_phase + pix_no.x * px_per_cycle * 2.0 * PI;
}

float getVPhase(vec2 uv) {
  float y = uv.y * u_originalSize.y;
  float phase = float(u_colorburstPhase);
  float line = y;

  // Switch field and restart line count for the bottom half when interlaced
  if (u_interlaced && uv.y > 0.5)
    line -= u_originalSize.y * 0.5;

  line = floor(line + 0.25);

  return mod(line + phase, 2.0);
}

float getDifferentialPhaseDistortion(float luma) {
  if (u_region == REGION_PAL)
    return luma * PI / 3.0;

  return 0.0;
}

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB || u_colorburstPhase < 0)
    return vec4(0.0);

  vec3 yuv = texture(u_source, v_texCoord).xyz;

  float phase, phaseDec;
  phase = phaseDec = getColorburstPhase(v_texCoord, yuv);

  phase += getDifferentialPhaseDistortion(yuv.x);

  float vPhase;
  if (u_region == REGION_PAL)
    vPhase = PI * getVPhase(v_texCoord);
  else
    vPhase = 0.0;

  if (u_region == REGION_NTSC)
    phaseDec += Tint * PI / 180.0;

  vec2 encodeChromaMod = vec2(cos(phase), sin(phase + vPhase));
  vec2 decodeChromaMod = vec2(cos(phaseDec), sin(phaseDec + vPhase));

  return vec4(encodeChromaMod, decodeChromaMod);
}