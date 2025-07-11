// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

uniform int Strength;

#define SIZE 4

// For performance reasons, the tap values are precomputed
// Set FILTER_DEBUG to 1 to compute them dynamically, then they can be tweaked.
// Once done, adjust tools/generate-ntsc-filters.py, run it, copy the output
// into the shader and set it back to 0
#define FILTER_DEBUG 1

#if FILTER_DEBUG
#define invsqrsigma (1.0/(2.0*sigma*sigma))

float gaussian(float x, float sigma) {
  return exp(-x * x * invsqrsigma);
}
#endif

vec4 hs_main() {
  if (Strength == 0)
    return texture(u_source, v_texCoord);

  float coeffs[SIZE];

  if (Strength == 1) {
#if FILTER_DEBUG
    for (int i = 0; i < SIZE; i++)
      coeffs[i] = gaussian(float(i + 1), 0.25);
#else
      coeffs[0] = 0.000335;
      coeffs[1] = 0.000000;
      coeffs[2] = 0.000000;
      coeffs[3] = 0.000000;
#endif
  } else if (Strength == 2) {
#if FILTER_DEBUG
    for (int i = 0; i < SIZE; i++)
      coeffs[i] = gaussian(float(i + 1), 0.47);
#else
      coeffs[0] = 0.103989;
      coeffs[1] = 0.000117;
      coeffs[2] = 0.000000;
      coeffs[3] = 0.000000;
#endif
  } else if (Strength == 3) {
#if FILTER_DEBUG
    for (int i = 0; i < SIZE; i++)
      coeffs[i] = gaussian(float(i + 1), 0.65);
#else
      coeffs[0] = 0.306226;
      coeffs[1] = 0.008794;
      coeffs[2] = 0.000024;
      coeffs[3] = 0.000000;
#endif
  } else if (Strength == 4) {
#if FILTER_DEBUG
    for (int i = 0; i < SIZE; i++)
      coeffs[i] = gaussian(float(i + 1), 0.8);
#else
      coeffs[0] = 0.457833;
      coeffs[1] = 0.043937;
      coeffs[2] = 0.000884;
      coeffs[3] = 0.000004;
#endif
  }

  vec2 dx = vec2(u_sourceSize.z, 0.0);
  vec3 signal = vec3(0.0);
  float sum = 0.0;

  // For any strength, we have the same amount of coefficients
  // while the rest are 0, so we can optimize this
  for (int i = 1; i <= Strength; i++) {
    vec3 tex = texture(u_source, v_texCoord - float(i) * dx).xyz +
               texture(u_source, v_texCoord + float(i) * dx).xyz;

    signal += tex * coeffs[i - 1];
    sum += coeffs[i - 1] * 2.0;
  }

  vec4 tex = texture(u_source, v_texCoord);
  signal += tex.xyz;
  sum++;

  signal /= sum;

  return vec4(signal, tex.w);
}