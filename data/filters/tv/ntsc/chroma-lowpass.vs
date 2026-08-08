#include "defs.inc"

#define TAPS 8

out float filter[TAPS + 1];

float hamming(int n) {
  float x = 2.0 * PI * float(n) / float(TAPS * 2);

  return 0.54 - 0.46 * cos(x);
}

void hs_main() {
  float sum = 0.0;

  for (int i = 0; i <= TAPS; i++) {
    filter[i] = hamming(TAPS - i);
    sum += filter[i];
  }

  for (int i = 0; i <= TAPS; i++)
    filter[i] /= sum;
}