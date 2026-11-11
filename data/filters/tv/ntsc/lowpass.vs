#include "defs.inc"
#include "funcs.inc"

#define TAPS 8
#define LUMA_SIGMA 1.75
#define CHROMA_SIGMA 3.0
#define SHARPNESS_RANGE 0.6

out vec2 taps[TAPS + 1];

uniform float Sharpness;

void hs_main() {
  float sum = 0.0;

  float gauss[TAPS + 1];

  for (int i = 0; i <= TAPS; i++) {
    gauss[i] = gaussian(float(i), LUMA_SIGMA);
    sum += gauss[i];
  }

  for (int i = 0; i <= TAPS; i++)
    gauss[i] /= sum;

  for (int i = 0; i <= TAPS; i++) {
    float luma = 2.0 * identity(i) - gauss[i] * sqrt(Sharpness) * SHARPNESS_RANGE;
    float chroma;

    if (SignalType == SIGNAL_RGB)
      chroma = identity(i);
    else
      chroma = gaussian(float(i), CHROMA_SIGMA);

    taps[i] = vec2(luma, chroma);
  }
}