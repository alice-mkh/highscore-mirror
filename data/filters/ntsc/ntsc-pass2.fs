// NTSC-Adaptive
// based on Themaister's NTSC shader

uniform float Scale;       // 1.0, goes from 0.2 to 2.5
uniform int Taps;          // 32, goes from 6 to 32
uniform float ChromaScaling; // 1.0, goes from 0.2 to 4.0
uniform float AntiRinging; // 0.5, goes from 0.0 to 1.0
uniform int Mode;

in float auto_res;

#define PI 3.14159265

#define MODE_ATARI 1
#define MODE_SEGA_8BIT 2
#define MODE_MEGA_DRIVE 3
#define MODE_NINTENDO 4
#define MODE_PC_ENGINE 5
#define MODE_PLAYSTATION 6

// For performance reasons, the luma and chroma filter tap values are precomputed
// Set FILTER_DEBUG to 1 to compute them dynamically, then they can be tweaked.
// Once done, adjust tools/generate-ntsc-filters.py, run it, copy the output
// into the shader and set it back to 0
#define FILTER_DEBUG 0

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
  int taps;
  float luma_filter[33];
  float chroma_filter[25];

  if (Mode == MODE_ATARI || Mode == MODE_SEGA_8BIT || Mode == MODE_MEGA_DRIVE || Mode == MODE_PLAYSTATION) {
    taps = 32;

#if FILTER_DEBUG
    int i;
    for (i = 0; i <= taps; i++)
      luma_filter[i] = luma_tap(i, taps, 3.0, 0.175);
#else
    luma_filter[0] = 0.003749;
    luma_filter[1] = 0.005688;
    luma_filter[2] = 0.005514;
    luma_filter[3] = 0.002271;
    luma_filter[4] = -0.003574;
    luma_filter[5] = -0.010067;
    luma_filter[6] = -0.014482;
    luma_filter[7] = -0.014546;
    luma_filter[8] = -0.009633;
    luma_filter[9] = -0.001294;
    luma_filter[10] = 0.007235;
    luma_filter[11] = 0.012463;
    luma_filter[12] = 0.012407;
    luma_filter[13] = 0.007825;
    luma_filter[14] = 0.002176;
    luma_filter[15] = 0.000071;
    luma_filter[16] = 0.004738;
    luma_filter[17] = 0.015596;
    luma_filter[18] = 0.027241;
    luma_filter[19] = 0.030741;
    luma_filter[20] = 0.017231;
    luma_filter[21] = -0.017284;
    luma_filter[22] = -0.067791;
    luma_filter[23] = -0.118782;
    luma_filter[24] = -0.146685;
    luma_filter[25] = -0.126134;
    luma_filter[26] = -0.038429;
    luma_filter[27] = 0.120535;
    luma_filter[28] = 0.335810;
    luma_filter[29] = 0.574443;
    luma_filter[30] = 0.792311;
    luma_filter[31] = 0.945069;
    luma_filter[32] = 1.000000;

#endif
  } else {
    taps = 24;

#if FILTER_DEBUG
    int i;
    for (i = 0; i <= taps; i++)
      luma_filter[i] = luma_tap(i, taps, 3.0, 0.175 / 256.0 * 320.0);
#else
    luma_filter[0] = 0.005514;
    luma_filter[1] = 0.001000;
    luma_filter[2] = -0.006905;
    luma_filter[3] = -0.013718;
    luma_filter[4] = -0.014546;
    luma_filter[5] = -0.007763;
    luma_filter[6] = 0.003180;
    luma_filter[7] = 0.011615;
    luma_filter[8] = 0.012407;
    luma_filter[9] = 0.006335;
    luma_filter[10] = 0.000414;
    luma_filter[11] = 0.002886;
    luma_filter[12] = 0.015596;
    luma_filter[13] = 0.029262;
    luma_filter[14] = 0.026533;
    luma_filter[15] = -0.006779;
    luma_filter[16] = -0.067791;
    luma_filter[17] = -0.128944;
    luma_filter[18] = -0.143894;
    luma_filter[19] = -0.067184;
    luma_filter[20] = 0.120535;
    luma_filter[21] = 0.394886;
    luma_filter[22] = 0.688883;
    luma_filter[23] = 0.915073;
    luma_filter[24] = 1.000000;
#endif
  }

#if FILTER_DEBUG
  {
    int i;
    for (i = 0; i <= 24; i++)
      chroma_filter[i] = chroma_tap(i, 24, 0.22, 0.42, 0.277, 0.0835, 0.00694);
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

  float res = Scale * auto_res;
  vec2 one_x = 0.25*u_originalSize.zz / res;
  vec3 signal = vec3(0.0);

  float offset = 0.0; float tf = 0.0; int i = 0; float j = 0.0;
  vec3 wsum = vec3(0.0);
  vec3 sums = wsum;
  vec3 tmp  = wsum;

  if (Mode == MODE_ATARI || Mode == MODE_SEGA_8BIT || Mode == MODE_MEGA_DRIVE || Mode == MODE_PLAYSTATION) {
    vec2 dx = vec2(one_x.x, 0.0); vec2 dx1 = dx;
    float iloop = max(float(Taps), 8.0);
    int loopstart = taps - int(iloop);

    float ltap = float(Taps) + 1.0;
    float cs_sub = iloop - iloop / ChromaScaling / 2.0;
    float ctap = 0.0;

    for (i = loopstart; i < 32; i++) {
      offset = float(i-loopstart); j = offset + 1.0; dx1 = (offset - iloop)*dx;
      sums = fetch_offset2(dx1); ctap = max(j-cs_sub, 0.0);
      tmp = vec3(luma_filter[i], vec2(ctap));
      wsum = wsum + tmp;
      signal += sums * tmp;
    }

    ctap = ltap - cs_sub;
    tmp = vec3(luma_filter[taps], vec2(ctap));
    wsum = wsum + wsum + tmp;
    signal += texture(u_source, v_texCoord).xyz * tmp;
    signal = signal / wsum;
  } else {
    one_x.y = one_x.y/ChromaScaling;
    vec3 dx = vec3(one_x.x, one_x.y, 0.0); vec3 dx1 = dx;

    float iloop = min(float(Taps), float(taps));
    int loopstart = int(24.0 - iloop);

    for (i = loopstart; i < 24; i++) {
      offset = float(i-loopstart); j = offset + 1.0; dx1.xy = (offset - iloop)*dx.xy;
      sums = fetch_offset3(dx1);
      tmp = vec3(luma_filter[i], vec2(chroma_filter[i]));
      wsum = wsum + tmp;
      signal += sums * tmp;
    }

    tmp = vec3(luma_filter[taps], chroma_filter[taps], chroma_filter[taps]);
    wsum = wsum + wsum + tmp;
    signal += texture(u_source, v_texCoord).xyz * tmp;
    signal = signal / wsum;
  }

  if (AntiRinging > 0.05) {
    vec2 dx = vec2(u_originalSize.z / min(res, 1.0), 0.0);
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