#include "defs.inc"
#include "funcs.inc"

#define TAPS 8
#define LUMA_CUTOFF 0.4
#define CHROMA_CUTOFF 0.035

out vec2 taps[TAPS + 1];

void hs_main() {
  for (int i = 0; i <= TAPS; i++) {
    float luma, chroma;

#if YC_SEPARATION == YC_SUBTRACT
    if (SignalType > SIGNAL_COMPOSITE)
      luma = identity(i);
    else
      luma = lowpassHamming(i, TAPS, LUMA_CUTOFF);
#else
    luma = identity(i);
#endif

    if (SignalType == SIGNAL_RGB)
      chroma = identity(i);
    else
      chroma = lowpassBlackman(i, TAPS, CHROMA_CUTOFF);

    taps[i] = vec2(luma, chroma);
  }
}