#include "defs.inc"
#include "funcs.inc"
#include "scale.inc"

#define TAPS 8

out vec2 filters[TAPS + 1];

#define NTSC_LOWER 0.56
#define NTSC_UPPER 1.65
#define NTSC_UPPER_RF 1.2

#define PAL_LOWER 0.65
#define PAL_UPPER 1.1
#define PAL_UPPER_RF 1.0

// Reference for the lowpass and bandpass filters
// https://www.analog.com/media/en/technical-documentation/dsp-book/dsp_book_Ch16.pdf

void hs_main() {
  if (SignalType > SIGNAL_SVIDEO || u_colorburst.x <= 0.0)
    return;

  float lowerBase, upperBase;

  if (u_region == REGION_PAL) {
    lowerBase = PAL_LOWER;
    upperBase = (SignalType == SIGNAL_RF) ? PAL_UPPER_RF : PAL_UPPER;
  } else {
    lowerBase = NTSC_LOWER;
    upperBase = (SignalType == SIGNAL_RF) ? NTSC_UPPER_RF : NTSC_UPPER;
  }

  float lower = lowerBase / u_colorburst.x / getScale();
  float upper = upperBase / u_colorburst.x / getScale();

  vec3 tmp[TAPS + 1];
  vec3 sum = vec3(0.0);

  for (int i = 0; i <= TAPS; i++) {
    // We create a bandpass filter from 2 lowpass filters
    tmp[i] = vec3(
      lowpassHamming(i, TAPS, lower),
      lowpassBlackman(i, TAPS, lower),
      lowpassBlackman(i, TAPS, upper)
    );
    sum += tmp[i];
  }

  // Need to normalize them all first, this is important
  for (int i = 0; i <= TAPS; i++)
    tmp[i] /= sum;

  for (int i = 0; i <= TAPS; i++) {
    filters[i] = vec2(
             tmp[i].x,                          // Low-pass
      invert(tmp[i].y + invert(tmp[i].z, i), i) // Bandpass
    );
  }
}