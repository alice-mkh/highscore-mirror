#include "defs.inc"
#include "scale.inc"

#ifdef PLATFORM_IS_MEGA_DRIVE_32X
#include "funcs.inc"

#define TAPS 2
#define CUTOFF 0.25

out float taps[TAPS + 1];
#endif

out vec2 originalTexCoord;

void hs_main() {
  float scale = getScale();
  float width = floor(u_originalSize.x * scale + 0.5);

  width = min(width, u_outputSize.x);

  float start = floor((u_outputSize.x - width) / 2.0);

  originalTexCoord = v_texCoord;

  v_texCoord.x = (v_texCoord.x - start * u_outputSize.z) / (width * u_outputSize.z);

  v_texCoord.x *= 1.0001;

#ifdef PLATFORM_IS_MEGA_DRIVE_32X
  for (int i = 0; i <= TAPS; i++)
    taps[i] = lowpassHamming(i, TAPS, CUTOFF);
#endif
}