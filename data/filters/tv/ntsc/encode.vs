#include "defs.inc"
#include "scale.inc"

#define TAPS 2

out float taps[TAPS + 1];
out vec2 originalTexCoord;

float hamming(int n) {
  float x = 2.0 * PI * float(n) / float(TAPS * 2);

  return 0.54 - 0.46 * cos(x);
}

float sinc(float x) {
  if (x == 0.0)
    return 1.0;

  return sin(x) / x;
}

float lowpassLuma(int i, float cutoff) {
  return sinc(2.0 * PI * cutoff * float(i)) * hamming(i + TAPS);
}

void hs_main() {
  float scale = getScale();
  float width = floor(u_originalSize.x * scale + 0.5);

  width = min(width, u_outputSize.x);

  float start = floor((u_outputSize.x - width) / 2.0);

  originalTexCoord = v_texCoord;

  v_texCoord.x = (v_texCoord.x - start * u_outputSize.z) / (width * u_outputSize.z);

  v_texCoord.x *= 1.0001;

  float cutoff;

// Mega Drive:
// https://www.youtube.com/watch?v=j-G02cjXpZ0
// https://nerdlypleasures.blogspot.com/2015/03/the-case-for-composite.html
// https://www.chrismcovell.com/gotRGB/rgb_compare2.html
// 32X:
// https://www.youtube.com/watch?v=akqTMnm1v54
// Saturn:
// https://youtu.be/f_OchOV_WDg?si=HYe6NeWTB96GkkGk&t=1150
// Ideally also needs a comb filter
#if defined(PLATFORM_IS_MEGA_DRIVE_32X)
  cutoff = 0.25;
#else
  cutoff = (u_region == REGION_PAL) ? 0.75 : 0.5;
#endif

  for (int i = 0; i <= TAPS; i++)
    taps[i] = lowpassLuma(i, cutoff);
}