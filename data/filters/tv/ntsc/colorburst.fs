uniform int SignalType;
uniform float Tint;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_RGB 2

#define PI 3.14159265

in vec2 originalTexCoord;

float getColorburstPhase(vec2 uv, vec3 yuv) {
  vec2 pix_no = uv * u_originalSize.xy;
  float width = u_originalSize.x - u_overscan.x - u_overscan.z;
  float phase = float(u_colorburstPhase);
  float line = pix_no.y;

  // Restart line count for the bottom half when interlaced
  if (u_interlaced && uv.y > 0.5)
    line -= u_originalSize.y * 0.5;

  line = floor(line + 0.25);

  bool PAL = (u_region == REGION_PAL);

  float chroma_phase;
  float px_per_cycle;

  if (u_platform == PLATFORM_ATARI_2600) {
    px_per_cycle = 1.0;
    chroma_phase = -PI / 2.0;
  }

  else if (u_platform == PLATFORM_ATARI_7800) {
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

  else if (u_platform == PLATFORM_SG1000 || u_platform == PLATFORM_MASTER_SYSTEM) {
    if (PAL) {
      px_per_cycle = 10.0 / 12.0;
      chroma_phase = 0.0;
    } else {
      px_per_cycle = 8.0 / 12.0;
      chroma_phase = -PI / 3.0;
    }
  }

  else if (u_platform == PLATFORM_MEGA_DRIVE || u_platform == PLATFORM_MEGA_DRIVE_32X) {
    if (PAL)
      px_per_cycle = 2560.0 / width / 12.0;
    else
      px_per_cycle = 2560.0 / width / 15.0;

    chroma_phase = PI / 2.0;
  }

  else if (u_platform == PLATFORM_SEGA_SATURN) {
    if (PAL)
      px_per_cycle = 2560.0 / width / 12.0;
    else
      px_per_cycle = 2560.0 / width / 15.0;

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
    float res = 1.0;

    if (width > 450.0)
      res = 0.5;

    if (PAL) {
      px_per_cycle = 2560.0 / width / 12.0;
      chroma_phase = PI / 2.0 * mod(line + phase, 4.0);
    } else {
      px_per_cycle = 8.0 / 12.0 * res;
      chroma_phase = PI * mod(line + phase, 2.0);
    }
  }

  return chroma_phase + pix_no.x * px_per_cycle * 2.0 * PI;
}

float getVSign(vec2 uv) {
  float y = uv.y * u_originalSize.y;
  float phase = float(u_colorburstPhase);
  float line = y;

  // Switch field and restart line count for the bottom half when interlaced
  if (u_interlaced && uv.y > 0.5)
    line -= u_originalSize.y * 0.5;

  line = floor(line + 0.25);

  if (mod(line + phase, 2.0) > 0.5)
    return -1.0;

  return 1.0;
}

float getDifferentialPhaseDistortion(float luma) {
  if (u_region == REGION_PAL) {
    if (u_platform == PLATFORM_NES)
      return luma * PI / 3.0;

    return luma * PI / 12.0;
  }

  return 0.0;
}

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB || u_colorburstPhase < 0)
    return vec4(0.0);

  vec3 yuv = texture(u_source, v_texCoord).xyz;

  float phase, phaseDec;
  phase = phaseDec = getColorburstPhase(v_texCoord, yuv);

  phase += getDifferentialPhaseDistortion(yuv.x);

  float vSign;
  if (u_region == REGION_PAL)
    vSign = getVSign(v_texCoord);
  else
    vSign = 1.0;

  vec2 encodeChromaMod = vec2(cos(phase), sin(phase * vSign));
  vec2 decodeChromaMod;

  if (u_region == REGION_NTSC) {
    float tint = Tint * PI / 180.0;

    decodeChromaMod = vec2(cos(phaseDec + tint), sin(phaseDec * vSign + tint));
  } else {
    decodeChromaMod = vec2(cos(phaseDec), sin(phaseDec * vSign));
  }

  return vec4(encodeChromaMod, decodeChromaMod);
}