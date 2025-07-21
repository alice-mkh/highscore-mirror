// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

// Filtering functions are based on Blargg's NTSC filter, originally licensed as
// LGPL-2.1-or-later

uniform int SignalType;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_COMPONENT 2

#define PI 3.14159265

// For performance reasons, the luma and chroma filter tap values are precomputed
// Set FILTER_DEBUG to 1 to compute them dynamically, then they can be tweaked.
// Once done, adjust tools/generate-ntsc-filters.py, run it, copy the output
// into the shader and set it back to 0
#define FILTER_DEBUG 0

#define KERNEL_SIZE 16

const mat3 yiq2rgb_mat = mat3(
  1.0, 0.956, 0.6210,
  1.0, -0.2720, -0.6474,
  1.0, -1.1060, 1.7046
);

vec3 yiq2rgb(vec3 yiq) {
  return yiq * yiq2rgb_mat;
}

vec3 rotate_hue(vec3 yuv, float angle) {
  mat3 rotate_mat = mat3(
    1.0,  0.0,        0.0,
    0.0, -sin(angle), cos(angle),
    0.0,  cos(angle), sin(angle)
  );

  return yuv * rotate_mat;
}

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

// Gaussian kernel
float chroma_tap(int i, int kernel_size, float bleed) {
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

  float x = float(i - kernel_size);

  return exp(cutoff * x * x);
}
#endif

vec4 hs_main() {
  float luma_filter[KERNEL_SIZE + 1];
  float chroma_filter[KERNEL_SIZE + 1];
  float sharp_filter[KERNEL_SIZE + 1];
  bool PAL = (u_region == REGION_PAL);

  if (SignalType == SIGNAL_COMPOSITE) {
    if (PAL) {
      if (u_platform == PLATFORM_ATARI_2600 || u_platform == PLATFORM_ATARI_7800) {
#if FILTER_DEBUG
        for (int i = 0; i <= KERNEL_SIZE; i++)
          luma_filter[i] = luma_tap(i, KERNEL_SIZE, 0.5, 0.1, 0.125);
#else
        luma_filter[0] = 0.011476;
        luma_filter[1] = -0.000086;
        luma_filter[2] = -0.042520;
        luma_filter[3] = -0.055351;
        luma_filter[4] = 0.102000;
        luma_filter[5] = 0.291463;
        luma_filter[6] = -0.001249;
        luma_filter[7] = -0.767085;
        luma_filter[8] = -0.733910;
        luma_filter[9] = 1.024700;
        luma_filter[10] = 2.454473;
        luma_filter[11] = -0.000289;
        luma_filter[12] = -5.197211;
        luma_filter[13] = -5.081115;
        luma_filter[14] = 6.761238;
        luma_filter[15] = 24.505161;
        luma_filter[16] = 33.139157;
#endif
      } else {
#if FILTER_DEBUG
        for (int i = 0; i <= KERNEL_SIZE; i++)
          luma_filter[i] = luma_tap(i, KERNEL_SIZE, 1.0, 0.1, 0.115);
#else
        luma_filter[0] = -0.001589;
        luma_filter[1] = 0.014171;
        luma_filter[2] = -0.007510;
        luma_filter[3] = -0.060366;
        luma_filter[4] = 0.075292;
        luma_filter[5] = 0.142987;
        luma_filter[6] = -0.317837;
        luma_filter[7] = -0.172528;
        luma_filter[8] = 0.854244;
        luma_filter[9] = -0.150631;
        luma_filter[10] = -1.768421;
        luma_filter[11] = 1.293332;
        luma_filter[12] = 2.802393;
        luma_filter[13] = -4.649158;
        luma_filter[14] = -4.181991;
        luma_filter[15] = 17.609281;
        luma_filter[16] = 33.139157;
#endif
      }
    } else {
      if (u_platform == PLATFORM_ATARI_2600 || u_platform == PLATFORM_ATARI_7800) {
#if FILTER_DEBUG
        for (int i = 0; i <= KERNEL_SIZE; i++)
          luma_filter[i] = luma_tap(i, KERNEL_SIZE, -0.1, 0.1, 0.2);
#else
        luma_filter[0] = -0.010959;
        luma_filter[1] = -0.019798;
        luma_filter[2] = 0.001144;
        luma_filter[3] = 0.094310;
        luma_filter[4] = 0.149982;
        luma_filter[5] = -0.085980;
        luma_filter[6] = -0.562350;
        luma_filter[7] = -0.559258;
        luma_filter[8] = 0.589229;
        luma_filter[9] = 1.992870;
        luma_filter[10] = 1.227475;
        luma_filter[11] = -2.665215;
        luma_filter[12] = -6.041144;
        luma_filter[13] = -2.445955;
        luma_filter[14] = 10.455917;
        luma_filter[15] = 26.071628;
        luma_filter[16] = 33.139157;
#endif
      } else {
#if FILTER_DEBUG
        for (int i = 0; i <= KERNEL_SIZE; i++)
          luma_filter[i] = luma_tap(i, KERNEL_SIZE, 0.0, 0.1, 0.2);
#else
        luma_filter[0] = 0.009936;
        luma_filter[1] = -0.005843;
        luma_filter[2] = -0.045353;
        luma_filter[3] = -0.035498;
        luma_filter[4] = 0.134042;
        luma_filter[5] = 0.269051;
        luma_filter[6] = -0.100508;
        luma_filter[7] = -0.811701;
        luma_filter[8] = -0.583690;
        luma_filter[9] = 1.230962;
        luma_filter[10] = 2.384172;
        luma_filter[11] = -0.366731;
        luma_filter[12] = -5.402168;
        luma_filter[13] = -4.782712;
        luma_filter[14] = 7.271972;
        luma_filter[15] = 24.733984;
        luma_filter[16] = 33.139157;
#endif
      }
    }
  }

  if (SignalType < SIGNAL_COMPONENT) {
#if FILTER_DEBUG
    for (int i = 0; i <= KERNEL_SIZE; i++)
      chroma_filter[i] = chroma_tap(i, KERNEL_SIZE, 0.0);
#else
    chroma_filter[0] =  0.000335;
    chroma_filter[1] =  0.000884;
    chroma_filter[2] =  0.002187;
    chroma_filter[3] =  0.005086;
    chroma_filter[4] =  0.011109;
    chroma_filter[5] =  0.022794;
    chroma_filter[6] =  0.043937;
    chroma_filter[7] =  0.079560;
    chroma_filter[8] =  0.135335;
    chroma_filter[9] =  0.216265;
    chroma_filter[10] =  0.324652;
    chroma_filter[11] =  0.457833;
    chroma_filter[12] =  0.606531;
    chroma_filter[13] =  0.754840;
    chroma_filter[14] =  0.882497;
    chroma_filter[15] =  0.969233;
    chroma_filter[16] =  1.000000;
#endif
  }

  if (SignalType > SIGNAL_COMPOSITE) {
#if FILTER_DEBUG
    for (int i = 0; i <= KERNEL_SIZE; i++)
      sharp_filter[i] = luma_tap(i, KERNEL_SIZE, 0.7, 0.2, 0.2);
#else
    sharp_filter[0] =  0.005229;
    sharp_filter[1] = -0.011971;
    sharp_filter[2] =  0.020166;
    sharp_filter[3] = -0.007611;
    sharp_filter[4] = -0.059816;
    sharp_filter[5] =  0.175832;
    sharp_filter[6] = -0.263563;
    sharp_filter[7] =  0.147778;
    sharp_filter[8] =  0.276037;
    sharp_filter[9] = -0.964031;
    sharp_filter[10] =  1.422486;
    sharp_filter[11] = -1.106823;
    sharp_filter[12] = -0.734630;
    sharp_filter[13] =  3.705019;
    sharp_filter[14] = -7.703411;
    sharp_filter[15] =  8.466366;
    sharp_filter[16] = 34.887301;
#endif
  }

  vec2 dx = vec2(u_sourceSize.z * 2.0, 0.0);
  vec3 signal = vec3(0.0);
  vec3 sum = vec3(0.0);
  vec3 filters;

  for (int i = 0; i < KERNEL_SIZE; i++) {
    if (SignalType == SIGNAL_COMPOSITE)
      filters = vec3(luma_filter[i], vec2(chroma_filter[i]));
    else if (SignalType == SIGNAL_SVIDEO)
      filters = vec3(sharp_filter[i], vec2(chroma_filter[i]));
    else
      filters = vec3(sharp_filter[i]);

    vec2 offset = float(i - KERNEL_SIZE) * dx;

    vec3 tex = texture(u_source, v_texCoord + offset).xyz +
               texture(u_source, v_texCoord - offset).xyz;

    signal += tex * filters;
    sum += filters * 2.0;
  }

  if (SignalType == SIGNAL_COMPOSITE)
    filters = vec3(luma_filter[KERNEL_SIZE], vec2(chroma_filter[KERNEL_SIZE]));
  else if (SignalType == SIGNAL_SVIDEO)
    filters = vec3(sharp_filter[KERNEL_SIZE], vec2(chroma_filter[KERNEL_SIZE]));
  else
    filters = vec3(sharp_filter[KERNEL_SIZE]);

  signal += texture(u_source, v_texCoord).xyz * filters;
  sum += filters;

  signal /= sum;

  if (PAL || SignalType == SIGNAL_COMPONENT)
    signal = rotate_hue(signal, 33.0 * PI / 180.0);

  vec3 rgb = yiq2rgb(signal);
  rgb = clamp(rgb, 0.0, 1.0);

  return vec4(rgb, 1.0);
}