#include "defs.inc"
#include "funcs.inc"
#include "scale.inc"

#define TAPS 4

out float taps[TAPS + 1];

void hs_main() {
  float cutoff;

  if (SignalType == SIGNAL_RGB)
    cutoff = 2.0;
  else if (SignalType == SIGNAL_RF)
    cutoff = 0.7;
  else
    cutoff = 1.0;

  for (int i = 0; i <= TAPS; i++)
    taps[i] = lowpassBlackman(i, TAPS, cutoff / u_colorburst.x / getScale());
}