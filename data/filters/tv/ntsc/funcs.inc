float blackman(int n, int taps) {
  float x = 2.0 * PI * float(n) / float(taps * 2);

  return 0.42 - 0.5 * cos(x) + 0.08 * cos(2.0 * x);
}

float hamming(int n, int taps) {
  float x = 2.0 * PI * float(n) / float(taps * 2);

  return 0.54 - 0.46 * cos(x);
}

float sinc(float x) {
  return (x == 0.0) ? 1.0 : sin(x) / x;
}

float gaussian(float x, float sigma) {
  return exp(-x * x / (2.0 * sigma * sigma));
}

float identity(int i) {
  return (i == 0) ? 1.0 : 0.0;
}

float invert(float f, int i) {
  return identity(i) - f;
}

float lowpassBlackman(int i, int taps, float cutoff) {
  return sinc(2.0 * PI * cutoff * float(i)) * blackman(i + taps, taps);
}

float lowpassHamming(int i, int taps, float cutoff) {
  return sinc(2.0 * PI * cutoff * float(i)) * hamming(i + taps, taps);
}