// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

// Filtering functions are based on Blargg's NTSC filter, originally licensed as
// LGPL-2.1-or-later

uniform int SignalType;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_COMPONENT 2
#define SIGNAL_RGB 3

#define KERNEL_SIZE 16

out float chromaFilter[KERNEL_SIZE + 1];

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
  if (SignalType >= SIGNAL_COMPONENT)
    return;

  float sum = 0.0;

  for (int i = 0; i <= KERNEL_SIZE; i++) {
    chromaFilter[i] = chroma_tap(i, 0.0);
    sum += chromaFilter[i];
  }

  for (int i = 0; i <= KERNEL_SIZE; i++)
    chromaFilter[i] /= sum;

  v_texCoord.x *= 1.0001;
}