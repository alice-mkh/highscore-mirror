#include "defs.inc"
#include "funcs.inc"

#define TAPS 8

#define SIGMA 3.0

out float taps[TAPS + 1];

uniform bool CombFilter;

void hs_main() {
  if (SignalType >= SIGNAL_SVIDEO || !CombFilter)
    return;

  for (int i = 0; i <= TAPS; i++)
    taps[i] = gaussian(float(i), SIGMA);
}