#include "defs.inc"
#include "scale.inc"

#define TAPS 4

out float filter[TAPS + 1];
out vec2 tapDistance;

float blackman(int n) {
  float x = 2.0 * PI * float(n) / float(TAPS * 2);

  return 0.42 - 0.5 * cos(x) + 0.08 * cos(2.0 * x);
}

void hs_main() {
  float chroma_freq = (u_region == REGION_PAL) ? 4.43361875 : 3.5795454545;
  float chroma_bandwidth = (u_region == REGION_PAL) ? (5.0 / 0.9) : (4.2 / 1.25);
  vec2 bandwidth;

  if (SignalType == SIGNAL_RGB)
    bandwidth = vec2(8.0);
  else if (SignalType == SIGNAL_SVIDEO)
    bandwidth = vec2(8.0, chroma_bandwidth);
  else if (SignalType == SIGNAL_COMPOSITE)
    bandwidth = vec2(8.0, -1.0);
  else
    bandwidth = vec2(chroma_bandwidth, -1.0);

  tapDistance = u_sourceSize.z * getScale() * u_colorburst.x * chroma_freq / bandwidth / float(TAPS * 2);

  float sum = 0.0;

  for (int i = 0; i <= TAPS; i++) {
    filter[i] = blackman(TAPS - i);
    sum += filter[i];
  }

  for (int i = 0; i <= TAPS; i++)
    filter[i] /= sum;
}