// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

// Filtering functions are based on Blargg's NTSC filter, originally licensed as
// LGPL-2.1-or-later

uniform int SignalType;
uniform float Sharpness;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_RGB 2

#define KERNEL_SIZE 16
#define LUMA_CUTOFF 0.2

out float lumaFilter[KERNEL_SIZE + 1];

#define PI 3.14159265

float blackman(int i) {
  float x = 2.0 * PI * float(i) / float(KERNEL_SIZE * 2);

  return 0.42 - 0.5 * cos(x) + 0.08 * cos(2.0 * x);
}

// Sinc with rolloff (dsf)
float luma_tap(int i, float resolution, float sharpness) {
  float rolloff = 1.0 + (sharpness - 1.0) * 0.032;
  float maxh = float(KERNEL_SIZE * 2);
  float pow_a_n = pow(rolloff, maxh);
  /* quadratic mapping to reduce negative (blurring) range */
  float to_angle = resolution + 1.0;
  to_angle = PI / maxh * LUMA_CUTOFF * (to_angle * to_angle + 1.0);

  int x = i - KERNEL_SIZE;
  float angle = float(x) * to_angle;
  float kernel;

  // instability occurs at center point with rolloff very close to 1.0
  if (x != 0 || pow_a_n > 1.056 || pow_a_n < 0.981) {
    float rolloff_cos_a = rolloff * cos(angle);
    float num = 1.0 - rolloff_cos_a -
                pow_a_n * cos(maxh * angle) +
                pow_a_n * rolloff * cos((maxh - 1.0) * angle);
    float den = 1.0 - rolloff_cos_a - rolloff_cos_a + rolloff * rolloff;
    float dsf = num / den;
    kernel = dsf - 0.5;
  } else {
    kernel = maxh;
  }

  return kernel * blackman(i);
}

void hs_main() {
  float res, sharpness = Sharpness;

  if (SignalType == SIGNAL_COMPOSITE) {
    res = 0.15;
  } else if (SignalType == SIGNAL_SVIDEO) {
    res = 0.3;
  } else {
    res = 0.8;
    sharpness = 1.0;
  }

  float sum = 0.0;

  for (int i = 0; i <= KERNEL_SIZE; i++) {
    lumaFilter[i] = luma_tap(i, res, sharpness);
    sum += lumaFilter[i];
  }

  for (int i = 0; i <= KERNEL_SIZE; i++)
    lumaFilter[i] /= sum;

  v_texCoord.x *= 1.0001;
}