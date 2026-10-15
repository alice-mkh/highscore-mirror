#include "defs.inc"
#include "funcs.inc"

#define TAPS 8
#define CUTOFF 0.035

out float taps[TAPS + 1];

void hs_main() {
  for (int i = 0; i <= TAPS; i++)
    taps[i] = lowpassBlackman(i, TAPS, CUTOFF);
}