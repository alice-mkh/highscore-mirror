#include "defs.inc"

#define TAPS 8

out float taps[TAPS + 1];

uniform float Sharpness;

#define SIGMA 2.0
#define invsqrsigma (1.0/(2.0*SIGMA*SIGMA))

float gaussian(float x) {
  return exp(-x*x*invsqrsigma);
}

float identity(int i) {
  return (i == 0) ? 1.0 : 0.0;
}

void hs_main() {
  float sum = 0.0;

  for (int i = 0; i <= TAPS; i++) {
    taps[i] = gaussian(float(i));
    sum += taps[i];
  }

  for (int i = 0; i <= TAPS; i++)
    taps[i] /= sum;

  sum = 0.0;

  for (int i = 0; i <= TAPS; i++) {
    if (Sharpness >= 1.0)
      taps[i] = 2.0 * identity(i) - taps[i] * sqrt((Sharpness - 1.0) * 0.5);
    else
      taps[i] = mix(identity(i), taps[i], (1.0 - Sharpness) * 0.5);

    sum += taps[i];
  }

  for (int i = 0; i <= TAPS; i++)
    taps[i] /= sum;
}