#include "defs.inc"
#include "funcs.inc"
#include "scale.inc"

#define TAPS 4

out float taps[TAPS + 1];

void hs_main() {
  float cutoff;

  if (SignalType == SIGNAL_RGB)
    cutoff = 1.5;
  else if (SignalType == SIGNAL_RF)
    cutoff = (u_region == REGION_PAL) ? 0.7 : 0.5;
  else
    cutoff = 1.0;

  for (int i = 0; i <= TAPS; i++)
    taps[i] = lowpassBlackman(i, TAPS, cutoff / u_colorburst.x / getScale());
}