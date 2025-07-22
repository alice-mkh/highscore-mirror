// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

uniform int SignalType;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_COMPONENT 2

#define SIZE 4

out float skipLowpass;
out float coeffs[SIZE];

#define invsqrsigma (1.0/(2.0*sigma*sigma))

float gaussian(float x, float sigma) {
  return exp(-x * x * invsqrsigma);
}

void hs_main() {
  if (SignalType > SIGNAL_COMPOSITE) {
    skipLowpass = 1.0;
    return;
  }

  float sigma;

  if (u_platform == PLATFORM_ATARI_7800) {
    sigma = 0.47;
  } else if (u_platform == PLATFORM_MEGA_DRIVE || u_platform == PLATFORM_SUPER_NES) {
    sigma = 0.7;
  } else if (u_platform == PLATFORM_MEGA_DRIVE_32X || u_platform == PLATFORM_SEGA_SATURN) {
    sigma = 0.8;
  } else {
    skipLowpass = 1.0;
    return;
  }

  for (int i = 0; i < SIZE; i++)
    coeffs[i] = gaussian(float(i + 1), sigma);

  skipLowpass = 0.0;
}