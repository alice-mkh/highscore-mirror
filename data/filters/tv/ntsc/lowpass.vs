#include "defs.inc"
#include "funcs.inc"
#include "scale.inc"

#define TAPS 8

#define NTSC_LOWER 0.2
#define PAL_LOWER 0.2

out float taps[TAPS + 1];

void hs_main() {
  if (SignalType == SIGNAL_RGB)
    return;

  float cutoff = (u_region == REGION_PAL ? PAL_LOWER : NTSC_LOWER) / u_colorburst.x / getScale();

  for (int i = 0; i <= TAPS; i++)
    taps[i] = lowpassBlackman(i, TAPS, cutoff);
}