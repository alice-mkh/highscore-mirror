#include "defs.inc"
#include "funcs.inc"
#include "scale.inc"

#define TAPS 4

out float taps[TAPS + 1];
out vec2 tapDistance;

void hs_main() {
  float chroma_freq = (u_region == REGION_PAL) ? 4.43361875 : 3.5795454545;
  float chroma_bandwidth = (u_region == REGION_PAL) ? (5.0 / 0.9) : (4.2 / 1.25);
  vec2 bandwidth;

  if (SignalType == SIGNAL_RGB)
    bandwidth = vec2(8.0);
  else if (SignalType == SIGNAL_SVIDEO)
    bandwidth = vec2(8.0, 5.0);
  else if (SignalType == SIGNAL_COMPOSITE)
    bandwidth = vec2(8.0, -1.0);
  else
    bandwidth = vec2(chroma_bandwidth, -1.0);

  tapDistance = u_sourceSize.z * getScale() * u_colorburst.x * chroma_freq / bandwidth / float(TAPS * 2);

  for (int i = 0; i <= TAPS; i++)
    taps[i] = blackman(TAPS - i, TAPS);
}