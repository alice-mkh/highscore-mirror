#include "defs.inc"
#include "funcs.inc"

#define TAPS 8
#define SIGMA 2.0

out float taps[TAPS + 1];

uniform float Sharpness;

void hs_main() {
  float sum = 0.0;

  for (int i = 0; i <= TAPS; i++) {
    taps[i] = gaussian(float(i), SIGMA);
    sum += taps[i];
  }

  for (int i = 0; i <= TAPS; i++)
    taps[i] /= sum;

  for (int i = 0; i <= TAPS; i++) {
    if (Sharpness >= 1.0)
      taps[i] = 2.0 * identity(i) - taps[i] * sqrt((Sharpness - 1.0) * 2.0 / 3.0);
    else
      taps[i] = mix(identity(i), taps[i], (1.0 - Sharpness) * 0.5);
  }
}