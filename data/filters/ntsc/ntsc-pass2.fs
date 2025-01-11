// NTSC-Adaptive
// based on Themaister's NTSC shader

uniform float Scale;       // 1.0, goes from 0.2 to 2.5
uniform int Taps;          // 32, goes from 6 to 32
uniform float ChromaScaling; // 1.0, goes from 0.2 to 4.0
uniform float AntiRinging; // 0.5, goes from 0.0 to 1.0
uniform int Mode;

in float auto_res;

#define MODE_ATARI 1
#define MODE_SEGA_8BIT 2
#define MODE_MEGA_DRIVE 3
#define MODE_NINTENDO 4
#define MODE_PC_ENGINE 5
#define MODE_PLAYSTATION 6
#define MODE_4PHASE 7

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

vec4 hs_main() {
  int taps;
  float luma_filter[33];
  float chroma_filter[25];

  if (Mode == MODE_ATARI || Mode == MODE_SEGA_8BIT || Mode == MODE_MEGA_DRIVE || Mode == MODE_PLAYSTATION) {
    taps = 32;

    luma_filter[0] = -0.000174844;
    luma_filter[1] = -0.000205844;
    luma_filter[2] = -0.000149453;
    luma_filter[3] = -0.000051693;
    luma_filter[4] = 0.000000000;
    luma_filter[5] = -0.000066171;
    luma_filter[6] = -0.000245058;
    luma_filter[7] = -0.000432928;
    luma_filter[8] = -0.000472644;
    luma_filter[9] = -0.000252236;
    luma_filter[10] = 0.000198929;
    luma_filter[11] = 0.000687058;
    luma_filter[12] = 0.000944112;
    luma_filter[13] = 0.000803467;
    luma_filter[14] = 0.000363199;
    luma_filter[15] = 0.000013422;
    luma_filter[16] = 0.000253402;
    luma_filter[17] = 0.001339461;
    luma_filter[18] = 0.002932972;
    luma_filter[19] = 0.003983485;
    luma_filter[20] = 0.00302668;
    luma_filter[21] = -0.001102056;
    luma_filter[22] = -0.008373026;
    luma_filter[23] = -0.016897700;
    luma_filter[24] = -0.022914480;
    luma_filter[25] = -0.021642347;
    luma_filter[26] = -0.008863273;
    luma_filter[27] = 0.017271957;
    luma_filter[28] = 0.054921920;
    luma_filter[29] = 0.098342579;
    luma_filter[30] = 0.139044281;
    luma_filter[31] = 0.168055832;
    luma_filter[32] = 0.178571429;
  } else if (Mode == MODE_NINTENDO || Mode == MODE_PC_ENGINE) {
    taps = 24;

    luma_filter[0] = -0.000012020;
    luma_filter[1] = -0.000022146;
    luma_filter[2] = -0.000013155;
    luma_filter[3] = -0.000012020;
    luma_filter[4] = -0.000049979;
    luma_filter[5] = -0.000113940;
    luma_filter[6] = -0.000122150;
    luma_filter[7] = -0.000005612;
    luma_filter[8] = 0.000170516;
    luma_filter[9] = 0.000237199;
    luma_filter[10] = 0.000169640;
    luma_filter[11] = 0.000285688;
    luma_filter[12] = 0.000984574;
    luma_filter[13] = 0.002018683;
    luma_filter[14] = 0.002002275;
    luma_filter[15] = -0.000909882;
    luma_filter[16] = -0.007049081;
    luma_filter[17] = -0.013222860;
    luma_filter[18] = -0.012606931;
    luma_filter[19] = 0.002460860;
    luma_filter[20] = 0.035868225;
    luma_filter[21] = 0.084016453;
    luma_filter[22] = 0.135563500;
    luma_filter[23] = 0.175261268;
    luma_filter[24] = 0.190176552;
  } else if (Mode == MODE_4PHASE) {
    taps = 24;

    luma_filter[0] = -0.000472644;
    luma_filter[1] = -0.000252236;
    luma_filter[2] = 0.000198929;
    luma_filter[3] = 0.000687058;
    luma_filter[4] = 0.000944112;
    luma_filter[5] = 0.000803467;
    luma_filter[6] = 0.000363199;
    luma_filter[7] = 0.000013422;
    luma_filter[8] = 0.000253402;
    luma_filter[9] = 0.001339461;
    luma_filter[10] = 0.002932972;
    luma_filter[11] = 0.003983485;
    luma_filter[12] = 0.003026683;
    luma_filter[13] = -0.001102056;
    luma_filter[14] = -0.008373026;
    luma_filter[15] = -0.016897700;
    luma_filter[16] = -0.022914480;
    luma_filter[17] = -0.021642347;
    luma_filter[18] = -0.028863273;
    luma_filter[19] = 0.027271957;
    luma_filter[20] = 0.054921920;
    luma_filter[21] = 0.098342579;
    luma_filter[22] = 0.139044281;
    luma_filter[23] = 0.168055832;
    luma_filter[24] = 0.178571429;
  }

  chroma_filter[0] = -0.000118847;
  chroma_filter[1] = -0.000271306;
  chroma_filter[2] = -0.000502642;
  chroma_filter[3] = -0.000930833;
  chroma_filter[4] = -0.001451013;
  chroma_filter[5] = -0.002064744;
  chroma_filter[6] = -0.002700432;
  chroma_filter[7] = -0.003241276;
  chroma_filter[8] = -0.003524948;
  chroma_filter[9] = -0.003350284;
  chroma_filter[10] = -0.002491729;
  chroma_filter[11] = -0.000721149;
  chroma_filter[12] = 0.002164659;
  chroma_filter[13] = 0.006313635;
  chroma_filter[14] = 0.011789103;
  chroma_filter[15] = 0.018545660;
  chroma_filter[16] = 0.026414396;
  chroma_filter[17] = 0.035100710;
  chroma_filter[18] = 0.044196567;
  chroma_filter[19] = 0.053207202;
  chroma_filter[20] = 0.061590275;
  chroma_filter[21] = 0.068803602;
  chroma_filter[22] = 0.074356193;
  chroma_filter[23] = 0.077856564;
  chroma_filter[24] = 0.079052396;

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
    float cs_sub = iloop - iloop / ChromaScaling / 2.0 / auto_res;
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