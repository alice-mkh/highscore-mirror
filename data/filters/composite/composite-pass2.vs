// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

// Filtering functions are based on Blargg's NTSC filter, originally licensed as
// LGPL-2.1-or-later

uniform int SignalType;
uniform float Sharpness;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_COMPONENT 2

#define KERNEL_SIZE 16

out float lumaFilter[KERNEL_SIZE + 1];
out float chromaFilter[KERNEL_SIZE + 1];

#define PI 3.14159265

float blackman(int i) {
  float x = 2.0 * PI * float(i) / float(KERNEL_SIZE * 2);

  return 0.42 - 0.5 * cos(x) + 0.08 * cos(2.0 * x);
}

// Sinc window
float luma_tap(int i, float resolution, float cutoff) {
  float to_angle = resolution + 1.0;
  float rolloff = 1.0 + Sharpness * 0.032;
  float maxh = float(KERNEL_SIZE * 2);
  float pow_a_n = pow(rolloff, maxh);
  to_angle = PI / maxh * cutoff * (to_angle * to_angle + 1.0);

  float x = float(i - KERNEL_SIZE);
  float angle = x * to_angle;

  float kernel = 0.0;

  // instability occurs at center point with rolloff very close to 1.0
  if (x > 1.056 || pow_a_n > 1.056 || pow_a_n < 0.981) {
    float rolloff_cos_a = rolloff * cos(angle);
    float num = 1.0 - rolloff_cos_a -
                pow_a_n * cos(maxh * angle) +
                pow_a_n * rolloff * cos((maxh - 1.0) * angle);
    float den = 1.0 - rolloff_cos_a - rolloff_cos_a + rolloff * rolloff;
    float dsf = num / den;
    kernel = dsf - 0.5;
  }

  return kernel * blackman(i);
}

// Gaussian kernel
float chroma_tap(int i, float bleed) {
  float cutoff_factor = -0.03125;
  float cutoff = bleed;
  if (cutoff < 0.0) {
    // keep extreme value accessible only near upper end of scale (1.0)
    cutoff *= cutoff;
    cutoff *= cutoff;
    cutoff *= cutoff;
    cutoff *= -30.0 / 0.65;
  }
  cutoff = cutoff_factor - 0.65 * cutoff_factor * cutoff;

  float x = float(i - KERNEL_SIZE);

  return exp(cutoff * x * x);
}

void hs_main() {
  bool PAL = (u_region == REGION_PAL);

  float luma[KERNEL_SIZE + 1];
  float chroma[KERNEL_SIZE + 1];

  float res, cutoff;

  if (SignalType == SIGNAL_COMPOSITE) {

    if (u_platform == PLATFORM_ATARI_2600 || u_platform == PLATFORM_ATARI_7800) {
      res = PAL ? 0.5 : -0.1;
      cutoff = PAL ? 0.12 : 0.2;
    } else {
      res = 0.0;
      cutoff = 0.2;
    }
  } else if (SignalType == SIGNAL_SVIDEO) {
    res = 0.2;
    cutoff = 0.2;
  } else {
    res = 0.7;
    cutoff = 0.2;
  }

  float sum = 0.0;

  for (int i = 0; i <= KERNEL_SIZE; i++) {
    lumaFilter[i] = luma_tap(i, res, cutoff);
    sum += lumaFilter[i];
  }

  for (int i = 0; i <= KERNEL_SIZE; i++)
    lumaFilter[i] /= sum;

  if (SignalType < SIGNAL_COMPONENT) {
    sum = 0.0;

    for (int i = 0; i <= KERNEL_SIZE; i++) {
      chromaFilter[i] = chroma_tap(i, 0.0);
      sum += chromaFilter[i];
    }

    for (int i = 0; i <= KERNEL_SIZE; i++)
      chromaFilter[i] /= sum;
  } else {
    for (int i = 0; i <= KERNEL_SIZE; i++)
      chromaFilter[i] = lumaFilter[i];
  }
}