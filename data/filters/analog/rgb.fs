// NTSC-Adaptive
// based on Themaister's NTSC shader

// Modified to emulate RGB signal

// Filtering functions are based on Blargg's NTSC filter, originally licensed as
// LGPL-2.1-or-later

#define PI 3.14159265

// For performance reasons, the luma and chroma filter tap values are precomputed
// Set FILTER_DEBUG to 1 to compute them dynamically, then they can be tweaked.
// Once done, adjust tools/generate-ntsc-filters.py, run it, copy the output
// into the shader and set it back to 0
#define FILTER_DEBUG 0

#define KERNEL_SIZE 16

#if FILTER_DEBUG
float blackman(int i, int kernel_size) {
  float x = 2.0 * PI * float(i) / float(kernel_size * 2);

  return 0.42659 - 0.49656 * cos(x) + 0.076849 * cos(2.0 * x);
}

// Sinc window
float luma_tap(int i, int kernel_size, float resolution, float sharpness, float cutoff) {
  float to_angle = resolution + 1.0;
  float rolloff = 1.0 + sharpness * 0.032;
  float maxh = float(kernel_size * 2);
  float pow_a_n = pow(rolloff, maxh);
  to_angle = PI / maxh * cutoff * (to_angle * to_angle + 1.0);

  float x = float(i - kernel_size);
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

  return kernel * blackman(i, kernel_size);
}
#endif

vec4 hs_main() {
  float rgb_filter[KERNEL_SIZE + 1];

#if FILTER_DEBUG
  for (int i = 0; i <= KERNEL_SIZE; i++)
    rgb_filter[i] = luma_tap(i, KERNEL_SIZE, 0.7, 0.2, 0.2);
#else
  rgb_filter[0] =  0.005229;
  rgb_filter[1] = -0.011971;
  rgb_filter[2] =  0.020166;
  rgb_filter[3] = -0.007611;
  rgb_filter[4] = -0.059816;
  rgb_filter[5] =  0.175832;
  rgb_filter[6] = -0.263563;
  rgb_filter[7] =  0.147778;
  rgb_filter[8] =  0.276037;
  rgb_filter[9] = -0.964031;
  rgb_filter[10] =  1.422486;
  rgb_filter[11] = -1.106823;
  rgb_filter[12] = -0.734630;
  rgb_filter[13] =  3.705019;
  rgb_filter[14] = -7.703411;
  rgb_filter[15] =  8.466366;
  rgb_filter[16] = 34.887301;
#endif

  vec2 dx = vec2(u_sourceSize.z * 2.0, 0.0);
  vec3 signal = vec3(0.0);
  vec3 sum = vec3(0.0);

  for (int i = 0; i < KERNEL_SIZE; i++) {
    vec3 filters = vec3(rgb_filter[i]);
    vec2 offset = float(i - KERNEL_SIZE) * dx;

    vec3 tex = texture(u_source, v_texCoord + offset).xyz +
               texture(u_source, v_texCoord - offset).xyz;

    signal += tex * filters;
    sum += filters * 2.0;
  }

  vec3 filters = vec3(rgb_filter[KERNEL_SIZE]);
  signal += texture(u_source, v_texCoord).xyz * filters;
  sum += filters;

  signal /= sum;

  vec3 rgb = clamp(signal, 0.0, 1.0);

  return vec4(rgb, 1.0);
}