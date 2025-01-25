// NTSC-Adaptive
// based on Themaister's NTSC shader

uniform float AntiRinging; // 0.5, goes from 0.0 to 1.0

in float auto_res;

#define PI 3.14159265

// For performance reasons, the luma and chroma filter tap values are precomputed
// Set FILTER_DEBUG to 1 to compute them dynamically, then they can be tweaked.
// Once done, adjust tools/generate-ntsc-filters.py, run it, copy the output
// into the shader and set it back to 0
#define FILTER_DEBUG 0

#define TAPS 24

vec3 fetch_offset2(vec2 dx) {
  return texture(u_source, v_texCoord + dx).xyz +
         texture(u_source, v_texCoord - dx).xyz;
}

vec3 fetch_offset3(vec3 dx) {
  return vec3(texture(u_source, v_texCoord + dx.xz).x +
              texture(u_source, v_texCoord - dx.xz).x,
              texture(u_source, v_texCoord + dx.yz).yz +
              texture(u_source, v_texCoord - dx.yz).yz);
}

const mat3 yiq_mat = mat3(
  0.2989, 0.5870, 0.1140,
  0.5959, -0.2744, -0.3216,
  0.2115, -0.5229, 0.3114
);

vec3 rgb2yiq(vec3 col) {
  return col * yiq_mat;
}

#if FILTER_DEBUG
// Lanczos kernel
float luma_tap(int i, int taps, float a, float b) {
  float x = float(taps - i) * b;

  if (i == taps)
    return 1.0;

  return a * sin(PI*x) * sin(PI*x/a) / (PI*PI*x*x);
}

// Flat top window function
float chroma_tap(int i, int taps, float a0, float a1, float a2, float a3, float a4) {
  float x = 0.5 - float(i) / float(taps * 2);

  return a0 +
         a1 * cos(2.0 * PI * x) +
         a2 * cos(4.0 * PI * x) +
         a3 * cos(6.0 * PI * x) +
         a4 * cos(8.0 * PI * x);
}
#endif

vec4 hs_main() {
  float luma_filter[TAPS + 1];
  float chroma_filter[TAPS + 1];

  if (u_originalSize.x * auto_res > 288.0) {
#if FILTER_DEBUG
    int i;
    for (i = 0; i <= TAPS; i++)
      luma_filter[i] = luma_tap(i, TAPS, 3.0, 0.155);
#else
    luma_filter[0] = 0.011586;
    luma_filter[1] = 0.013062;
    luma_filter[2] = 0.010450;
    luma_filter[3] = 0.005436;
    luma_filter[4] = 0.001022;
    luma_filter[5] = 0.000347;
    luma_filter[6] = 0.005221;
    luma_filter[7] = 0.014882;
    luma_filter[8] = 0.025551;
    luma_filter[9] = 0.031138;
    luma_filter[10] = 0.025098;
    luma_filter[11] = 0.003026;
    luma_filter[12] = -0.034782;
    luma_filter[13] = -0.081697;
    luma_filter[14] = -0.124791;
    luma_filter[15] = -0.146883;
    luma_filter[16] = -0.130341;
    luma_filter[17] = -0.061800;
    luma_filter[18] = 0.063408;
    luma_filter[19] = 0.238410;
    luma_filter[20] = 0.444513;
    luma_filter[21] = 0.653831;
    luma_filter[22] = 0.834413;
    luma_filter[23] = 0.956732;
    luma_filter[24] = 1.000000;
#endif
  } else {
#if FILTER_DEBUG
    int i;
    for (i = 0; i <= TAPS; i++)
      luma_filter[i] = luma_tap(i, TAPS, 3.0, 0.155 / 256.0 * 320.0);
#else
    luma_filter[0] = -0.012371;
    luma_filter[1] = -0.015146;
    luma_filter[2] = -0.011907;
    luma_filter[3] = -0.003540;
    luma_filter[4] = 0.006146;
    luma_filter[5] = 0.012362;
    luma_filter[6] = 0.012202;
    luma_filter[7] = 0.006764;
    luma_filter[8] = 0.001022;
    luma_filter[9] = 0.001024;
    luma_filter[10] = 0.009621;
    luma_filter[11] = 0.023097;
    luma_filter[12] = 0.031138;
    luma_filter[13] = 0.021169;
    luma_filter[14] = -0.014168;
    luma_filter[15] = -0.069726;
    luma_filter[16] = -0.124791;
    luma_filter[17] = -0.147002;
    luma_filter[18] = -0.103110;
    luma_filter[19] = 0.026959;
    luma_filter[20] = 0.238410;
    luma_filter[21] = 0.497767;
    luma_filter[22] = 0.749695;
    luma_filter[23] = 0.932953;
    luma_filter[24] = 1.000000;
#endif
  }

#if FILTER_DEBUG
  {
    int i;
    for (i = 0; i <= TAPS; i++)
      chroma_filter[i] = chroma_tap(i, TAPS, 0.22, 0.42, 0.277, 0.0835, 0.00694);
  }
#else
  chroma_filter[0] =  0.000440;
  chroma_filter[1] =  0.000021;
  chroma_filter[2] = -0.001373;
  chroma_filter[3] = -0.004115;
  chroma_filter[4] = -0.008701;
  chroma_filter[5] = -0.015572;
  chroma_filter[6] = -0.024881;
  chroma_filter[7] = -0.036239;
  chroma_filter[8] = -0.048470;
  chroma_filter[9] = -0.059452;
  chroma_filter[10] = -0.066080;
  chroma_filter[11] = -0.064418;
  chroma_filter[12] = -0.050060;
  chroma_filter[13] = -0.018684;
  chroma_filter[14] =  0.033242;
  chroma_filter[15] =  0.107715;
  chroma_filter[16] =  0.204530;
  chroma_filter[17] =  0.320833;
  chroma_filter[18] =  0.451001;
  chroma_filter[19] =  0.586937;
  chroma_filter[20] =  0.718761;
  chroma_filter[21] =  0.835852;
  chroma_filter[22] =  0.928091;
  chroma_filter[23] =  0.987122;
  chroma_filter[24] =  1.007440;
#endif

  vec2 one_x = 0.25*u_originalSize.zz / auto_res;
  vec3 signal = vec3(0.0);

  float offset = 0.0; int i = 0; float j = 0.0;
  vec3 wsum = vec3(0.0);
  vec3 sums = wsum;
  vec3 tmp  = wsum;

  vec3 dx = vec3(one_x.x, one_x.y, 0.0); vec3 dx1 = dx;

  float iloop = min(float(TAPS), float(TAPS));
  int loopstart = TAPS - int(iloop);

  for (i = loopstart; i < TAPS; i++) {
    offset = float(i-loopstart); j = offset + 1.0; dx1.xy = (offset - iloop)*dx.xy;
    sums = fetch_offset3(dx1);
    tmp = vec3(luma_filter[i], vec2(chroma_filter[i]));
    wsum = wsum + tmp;
    signal += sums * tmp;
  }

  tmp = vec3(luma_filter[TAPS], chroma_filter[TAPS], chroma_filter[TAPS]);
  wsum = wsum + wsum + tmp;
  signal += texture(u_source, v_texCoord).xyz * tmp;
  signal = signal / wsum;

  if (AntiRinging > 0.05) {
    vec2 dx = vec2(u_originalSize.z / min(auto_res, 1.0), 0.0);
    float a = texture(u_source, v_texCoord - 1.5*dx).a;
    float b = texture(u_source, v_texCoord - 0.5*dx).a;
    float c = texture(u_source, v_texCoord + 1.5*dx).a;
    float d = texture(u_source, v_texCoord + 0.5*dx).a;
    float e = texture(u_source, v_texCoord         ).a;
    signal.x = mix(signal.x, clamp(signal.x, min(min(min(a,b),min(c,d)),e), max(max(max(a,b),max(c,d)),e)), AntiRinging);
  }

  vec3 orig = rgb2yiq(texture(u_original, v_texCoord).rgb);

  signal.x = clamp(signal.x, -1.0, 1.0);
  vec3 rgb = signal;

  return vec4(rgb, orig.x);
}