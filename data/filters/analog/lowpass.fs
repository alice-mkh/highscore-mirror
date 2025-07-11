// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

uniform int Strength;

#define SIZE 4

// For performance reasons, the tap values are precomputed
// Set FILTER_DEBUG to 1 to compute them dynamically, then they can be tweaked.
// Once done, adjust tools/generate-ntsc-filters.py, run it, copy the output
// into the shader and set it back to 0
#define FILTER_DEBUG 0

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
      coeffs[i] = gaussian(float(i + 1), 0.23);
#else
      coeffs[0] = 0.000079;
      coeffs[1] = 0.000000;
      coeffs[2] = 0.000000;
      coeffs[3] = 0.000000;
#endif
  } else if (Strength == 2) {
#if FILTER_DEBUG
    for (int i = 0; i < SIZE; i++)
      coeffs[i] = gaussian(float(i + 1), 0.46);
#else
      coeffs[0] = 0.094142;
      coeffs[1] = 0.000079;
      coeffs[2] = 0.000000;
      coeffs[3] = 0.000000;
#endif
  } else if (Strength == 3) {
#if FILTER_DEBUG
    for (int i = 0; i < SIZE; i++)
      coeffs[i] = gaussian(float(i + 1), 0.69);
#else
      coeffs[0] = 0.349868;
      coeffs[1] = 0.014984;
      coeffs[2] = 0.000079;
      coeffs[3] = 0.000000;
#endif
  } else if (Strength == 4) {
#if FILTER_DEBUG
    for (int i = 0; i < SIZE; i++)
      coeffs[i] = gaussian(float(i + 1), 0.92);
#else
      coeffs[0] = 0.553919;
      coeffs[1] = 0.094142;
      coeffs[2] = 0.004909;
      coeffs[3] = 0.000079;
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