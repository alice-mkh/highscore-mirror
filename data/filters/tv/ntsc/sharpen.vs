#include "defs.inc"

#define TAPS 16
#define LUMA_CUTOFF 0.2

out float filter[TAPS + 1];

uniform float Sharpness;

float blackman(int n) {
  float x = 2.0 * PI * float(n) / float(TAPS * 2);

  return 0.42 - 0.5 * cos(x) + 0.08 * cos(2.0 * x);
}

// Sinc with rolloff (dsf)
// Based on Blargg's NTSC filter, licensed as LGPL-2.1-or-later
float sharpen(int i, float resolution, float sharpness) {
  float rolloff = 1.0 + (sharpness - 1.0) * 0.032;
  float maxh = float(TAPS * 2);
  float pow_a_n = pow(rolloff, maxh);
  /* quadratic mapping to reduce negative (blurring) range */
  float to_angle = resolution + 1.0;
  to_angle = PI / maxh * LUMA_CUTOFF * (to_angle * to_angle + 1.0);

  int x = i - TAPS;
  float angle = float(x) * to_angle;
  float kernel;

  // instability occurs at center point with rolloff very close to 1.0
  if (x != 0 || pow_a_n > 1.056 || pow_a_n < 0.981) {
    float rolloff_cos_a = rolloff * cos(angle);
    float num = 1.0 - rolloff_cos_a -
                pow_a_n * cos(maxh * angle) +
                pow_a_n * rolloff * cos((maxh - 1.0) * angle);
    float den = 1.0 - rolloff_cos_a - rolloff_cos_a + rolloff * rolloff;
    float dsf = num / den;
    kernel = dsf - 0.5;
  } else {
    kernel = maxh;
  }

  return kernel * blackman(i);
}

void hs_main() {
  float sum = 0.0;
  float res, sharpnessMultiplier;

  if (SignalType >= SIGNAL_SVIDEO) {
    res = 0.7;
  } else if (SignalType == SIGNAL_COMPOSITE) {
#if YC_SEPARATION == YC_COMB
    res = 0.7;
#else
    res = (u_region == REGION_PAL ? 0.25 : 0.2);
#endif
  } else {
#if YC_SEPARATION == YC_COMB
    res = 0.7;
#else
    res = (u_region == REGION_PAL ? 0.2 : 0.15);
#endif
  }

  sharpnessMultiplier = 1.0;

#if YC_SEPARATION == YC_NOTCH
  if (SignalType <= SIGNAL_COMPOSITE)
    sharpnessMultiplier = 1.5;
#endif

  for (int i = 0; i <= TAPS; i++) {
    filter[i] = sharpen(TAPS - i, res, Sharpness * sharpnessMultiplier);
    sum += filter[i];
  }

  for (int i = 0; i <= TAPS; i++)
    filter[i] /= sum;
}