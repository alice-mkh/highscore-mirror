#include "defs.inc"
#include "funcs.inc"
#include "scale.inc"

#define TAPS 8

out float taps[TAPS + 1];

void hs_main() {
  if (SignalType == SIGNAL_RGB)
    return;

  for (int i = 0; i <= TAPS; i++)
    taps[i] = lowpassBlackman(i, TAPS, 0.0);
}