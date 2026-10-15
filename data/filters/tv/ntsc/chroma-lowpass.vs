#include "defs.inc"

#define TAPS 8

out float taps[TAPS + 1];

#define CUTOFF 0.035

float blackman(int n) {
  float x = 2.0 * PI * float(n) / float(TAPS * 2);

  return 0.42 - 0.5 * cos(x) + 0.08 * cos(2.0 * x);
}

float sinc(float x) {
  if (x == 0.0)
    return 1.0;

  return sin(x) / x;
}

float lowpassChroma(int i, float cutoff) {
  return sinc(2.0 * PI * cutoff * float(i)) * blackman(i + TAPS);
}

void hs_main() {
  for (int i = 0; i <= TAPS; i++)
    taps[i] = lowpassChroma(i, CUTOFF);
}