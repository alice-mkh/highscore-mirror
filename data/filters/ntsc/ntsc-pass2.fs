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
      luma_filter[i] = luma_tap(i, taps, 2.8, 0.175);
#else
    luma_filter[0]  =  0.000000;
    luma_filter[1]  =  0.001829;
    luma_filter[2]  =  0.002785;
    luma_filter[3]  =  0.001429;
    luma_filter[4]  = -0.002582;
    luma_filter[5]  = -0.008034;
    luma_filter[6]  = -0.012505;
    luma_filter[7]  = -0.013430;
    luma_filter[8]  = -0.009453;
    luma_filter[9]  = -0.001348;
    luma_filter[10] =  0.008028;
    luma_filter[11] =  0.014892;
    luma_filter[12] =  0.016376;
    luma_filter[13] =  0.012156;
    luma_filter[14] =  0.004967;
    luma_filter[15] = -0.000491;
    luma_filter[16] =  0.000000;
    luma_filter[17] =  0.007421;
    luma_filter[18] =  0.017864;
    luma_filter[19] =  0.023157;
    luma_filter[20] =  0.014057;
    luma_filter[21] = -0.014860;
    luma_filter[22] = -0.060518;
    luma_filter[23] = -0.109069;
    luma_filter[24] = -0.137660;
    luma_filter[25] = -0.120422;
    luma_filter[26] = -0.037190;
    luma_filter[27] =  0.117904;
    luma_filter[28] =  0.331211;
    luma_filter[29] =  0.570083;
    luma_filter[30] =  0.789665;
    luma_filter[31] =  0.944285;
    luma_filter[32] =  1.000000;
#endif
  } else {
    taps = 24;

#if FILTER_DEBUG
    int i;
    for (i = 0; i <= taps; i++)
      luma_filter[i] = luma_tap(i, taps, 1.8, 0.19);
#else
    luma_filter[0] = 0.008568;
    luma_filter[1] = 0.008540;
    luma_filter[2] = 0.004743;
    luma_filter[3] = -0.000226;
    luma_filter[4] = -0.002539;
    luma_filter[5] = -0.000230;
    luma_filter[6] = 0.004667;
    luma_filter[7] = 0.006957;
    luma_filter[8] = 0.002051;
    luma_filter[9] = -0.009846;
    luma_filter[10] = -0.022532;
    luma_filter[11] = -0.027395;
    luma_filter[12] = -0.020089;
    luma_filter[13] = -0.005647;
    luma_filter[14] = 0.002711;
    luma_filter[15] = -0.007709;
    luma_filter[16] = -0.036986;
    luma_filter[17] = -0.064904;
    luma_filter[18] = -0.054586;
    luma_filter[19] = 0.031492;
    luma_filter[20] = 0.209726;
    luma_filter[21] = 0.459438;
    luma_filter[22] = 0.722980;
    luma_filter[23] = 0.924503;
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
  chroma_filter[0] = 0.000044;
  chroma_filter[1] = 0.000002;
  chroma_filter[2] = -0.000137;
  chroma_filter[3] = -0.000411;
  chroma_filter[4] = -0.000870;
  chroma_filter[5] = -0.001557;
  chroma_filter[6] = -0.002488;
  chroma_filter[7] = -0.003624;
  chroma_filter[8] = -0.004847;
  chroma_filter[9] = -0.005945;
  chroma_filter[10] = -0.006608;
  chroma_filter[11] = -0.006442;
  chroma_filter[12] = -0.005006;
  chroma_filter[13] = -0.001868;
  chroma_filter[14] = 0.003324;
  chroma_filter[15] = 0.010771;
  chroma_filter[16] = 0.020453;
  chroma_filter[17] = 0.032083;
  chroma_filter[18] = 0.045100;
  chroma_filter[19] = 0.058694;
  chroma_filter[20] = 0.071876;
  chroma_filter[21] = 0.083585;
  chroma_filter[22] = 0.092809;
  chroma_filter[23] = 0.098712;
  chroma_filter[24] = 0.100744;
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