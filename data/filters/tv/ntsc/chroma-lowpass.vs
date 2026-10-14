#include "defs.inc"

#define TAPS 8

out float taps[TAPS + 1];

// Compensate for the luma trap
#if defined(PLATFORM_IS_MEGA_DRIVE) || defined(PLATFORM_IS_MEGA_DRIVE_32X) || defined(PLATFORM_IS_SEGA_SATURN)
#define SIGMA 2.0
#else
#define SIGMA 3.0
#endif

#define invsqrsigma (1.0/(2.0*SIGMA*SIGMA))

float gaussian(float x) {
  return exp(-x*x*invsqrsigma);
}

void hs_main() {
  for (int i = 0; i <= TAPS; i++)
    taps[i] = gaussian(float(i));
}