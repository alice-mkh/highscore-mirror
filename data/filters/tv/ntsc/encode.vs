#include "defs.inc"
#include "scale.inc"

#include "funcs.inc"

// Mega Drive:
// https://www.youtube.com/watch?v=j-G02cjXpZ0
// https://nerdlypleasures.blogspot.com/2015/03/the-case-for-composite.html
// https://www.chrismcovell.com/gotRGB/rgb_compare2.html
// 32X:
// https://www.youtube.com/watch?v=akqTMnm1v54
// https://www.youtube.com/watch?v=RH_TcjpKdqo
// Saturn:
// https://youtu.be/f_OchOV_WDg?si=HYe6NeWTB96GkkGk&t=1150
// Ideally also needs a comb filter

#define TAPS 4
#if PLATFORM == PLATFORM_MEGA_DRIVE_32X || (PLATFORM == PLATFORM_MEGA_DRIVE && defined(MEGA_DRIVE_32X))
#define CUTOFF_NTSC vec2(1.3, 1.15)
#define CUTOFF_PAL vec2(1.3, 1.15)
#elif PLATFORM == PLATFORM_MEGA_DRIVE
#define CUTOFF_NTSC vec2(1.85, 1.15)
#define CUTOFF_PAL vec2(1.3, 1.15)

#elif PLATFORM == PLATFORM_SUPER_NES
#define CUTOFF_NTSC vec2(-1.0, 1.75)
#define CUTOFF_PAL vec2(-1.0, 1.75)
#else
#define CUTOFF_NTSC vec2(-1.0, 1.2)
#define CUTOFF_PAL vec2(-1.0, 1.2)
#endif

out vec2 taps[TAPS + 1];

out vec2 originalTexCoord;

void hs_main() {
  float scale = getScale();
  float width = floor(u_originalSize.x * scale + 0.5);

  width = min(width, u_outputSize.x);

  float start = floor((u_outputSize.x - width) / 2.0);

  originalTexCoord = v_texCoord;

  v_texCoord.x = (v_texCoord.x - start * u_outputSize.z) / (width * u_outputSize.z);

  v_texCoord.x *= 1.0001;

  if (SignalType <= SIGNAL_SVIDEO) {
    vec2 cutoff = (u_region == REGION_PAL) ? CUTOFF_PAL : CUTOFF_NTSC;

    if (u_colorburst.x == 0.0)
      cutoff = vec2(-1.0);
    else
      cutoff /= u_colorburst.x * getScale();

    for (int i = 0; i <= TAPS; i++) {
      taps[i] = vec2(
        cutoff.x < 0.0 ? identity(i) : lowpassHamming(i, TAPS, cutoff.x),
        cutoff.y < 0.0 ? identity(i) : lowpassBlackman(i, TAPS, cutoff.y)
      );
    }
  }
}