#include "defs.inc"
#include "funcs.inc"
#include "scale.inc"

#define TAPS 8

out float taps[TAPS + 1];
out float chromaGain;

#define NTSC_CUTOFF 0.6
#define PAL_CUTOFF 0.7

void hs_main() {
  chromaGain = getChromaGain();

  if (SignalType >= SIGNAL_SVIDEO || u_colorburst.x <= 0.0)
    return;

  float cutoff = (u_region == REGION_PAL) ? PAL_CUTOFF : NTSC_CUTOFF;

  for (int i = 0; i <= TAPS; i++)
    taps[i] = lowpassHamming(i, TAPS, cutoff / u_colorburst.x / getScale());
}