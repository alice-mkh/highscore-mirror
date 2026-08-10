#include "defs.inc"
#include "scale.inc"

#define TAPS 8

out vec2 filters[TAPS + 1];

#define NTSC_LOWER 0.64
#define NTSC_UPPER 1.65
#define NTSC_UPPER_RF 1.0

#define PAL_LOWER 0.8
#define PAL_UPPER 1.35
#define PAL_UPPER_RF 0.9

// Reference for the lowpass and bandpass filters
// https://www.analog.com/media/en/technical-documentation/dsp-book/dsp_book_Ch16.pdf

float blackman(int n) {
  float x = 2.0 * PI * float(n) / float(TAPS * 2);

  return 0.42 - 0.5 * cos(x) + 0.08 * cos(2.0 * x);
}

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
#if YC_SEPARATION != YC_NOTCH
  return (i == 0) ? 1.0 : 0.0;
#endif

  return sinc(2.0 * PI * cutoff * float(i)) * hamming(i + TAPS);
}

float lowpassChroma(int i, float cutoff) {
#if YC_SEPARATION == YC_COMB
  return (i == 0) ? 1.0 : 0.0;
#endif

  return sinc(2.0 * PI * cutoff * float(i)) * blackman(i + TAPS);
}

float invert(float f, int i) {
  if (i == 0)
    return -f + 1.0;

  return -f;
}

void hs_main() {
  if (SignalType > SIGNAL_SVIDEO)
    return;

  float lowerBase, upperBase;

  if (u_region == REGION_PAL) {
    lowerBase = PAL_LOWER;
    upperBase = (SignalType == SIGNAL_RF) ? PAL_UPPER_RF : PAL_UPPER;
  } else {
    lowerBase = NTSC_LOWER;
    upperBase = (SignalType == SIGNAL_RF) ? NTSC_UPPER_RF : NTSC_UPPER;
  }

  float lower = lowerBase / u_colorburst.x / getScale();
  float upper = upperBase / u_colorburst.x / getScale();

  vec3 tmp[TAPS + 1];
  vec3 sum = vec3(0.0);

  for (int i = 0; i <= TAPS; i++) {
    // We create a bandpass filter from 2 lowpass filters
    tmp[i] = vec3(
      lowpassLuma(i, lower),
      lowpassChroma(i, lower),
      lowpassChroma(i, upper)
    );
    sum += tmp[i];
  }

  // Need to normalize them all first, this is important
  for (int i = 0; i <= TAPS; i++)
    tmp[i] /= sum;

  for (int i = 0; i <= TAPS; i++) {
    filters[i] = vec2(
             tmp[i].x,                          // Low-pass
      invert(tmp[i].y + invert(tmp[i].z, i), i) // Bandpass
    );
  }
}