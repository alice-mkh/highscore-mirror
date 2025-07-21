// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

uniform int SignalType;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_COMPONENT 2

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
  float coeffs[SIZE];
  int length = 0;

  if (SignalType > SIGNAL_COMPOSITE)
    return texture(u_source, v_texCoord);

  if (u_platform == PLATFORM_ATARI_7800) {
#if FILTER_DEBUG
    for (int i = 0; i < SIZE; i++)
      coeffs[i] = gaussian(float(i + 1), 0.47);
#else
    coeffs[0] = 0.103989;
    coeffs[1] = 0.000117;
    coeffs[2] = 0.000000;
    coeffs[3] = 0.000000;
#endif
    length = 2;
  }

  else if (u_platform == PLATFORM_MEGA_DRIVE || u_platform == PLATFORM_SUPER_NES) {
#if FILTER_DEBUG
    for (int i = 0; i < SIZE; i++)
      coeffs[i] = gaussian(float(i + 1), 0.7);
#else
    coeffs[0] = 0.360448;
    coeffs[1] = 0.016880;
    coeffs[2] = 0.000103;
    coeffs[3] = 0.000000;
#endif
    length = 3;
  }

  else if (u_platform == PLATFORM_MEGA_DRIVE_32X || u_platform == PLATFORM_SEGA_SATURN) {
#if FILTER_DEBUG
    for (int i = 0; i < SIZE; i++)
      coeffs[i] = gaussian(float(i + 1), 0.8);
#else
    coeffs[0] = 0.457833;
    coeffs[1] = 0.043937;
    coeffs[2] = 0.000884;
    coeffs[3] = 0.000004;
#endif
    length = 4;
  }

  else {
    return texture(u_source, v_texCoord);
  }

  vec2 dx = vec2(u_sourceSize.z, 0.0);
  vec3 signal = vec3(0.0);
  float sum = 0.0;

  for (int i = 1; i <= length; i++) {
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