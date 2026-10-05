#include "defs.inc"

#define TAPS 8

out float taps[TAPS + 1];

#define SIGMA 4.0
#define invsqrsigma (1.0/(2.0*SIGMA*SIGMA))

float gaussian(float x) {
  return exp(-x*x*invsqrsigma);
}

void hs_main() {
  float sum = 0.0;

  for (int i = 0; i <= TAPS; i++) {
    taps[i] = gaussian(float(i));
    sum += taps[i];
  }

  for (int i = 0; i <= TAPS; i++)
    taps[i] /= sum;
}