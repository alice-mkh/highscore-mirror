#include "defs.inc"

#define TAPS 8

out float taps[TAPS + 1];

// Based on Blargg's NTSC filter, licensed as LGPL-2.1-or-later
float gaussian(int i) {
  float x = float(i);

  return exp(-0.03125 * x * x);
}

void hs_main() {
  float sum = 0.0;

  for (int i = 0; i <= TAPS; i++) {
    taps[i] = gaussian(i);
    sum += taps[i];
  }

  for (int i = 0; i <= TAPS; i++)
    taps[i] /= sum;
}