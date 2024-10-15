uniform float CrtGamma; // 2.5
uniform float MonitorGamma; // 2.2
uniform int Phases; // 3 (256px, Nintendo consoles) or 2 (320px, everything else)

#define fetch_offset(offset, one_x) \
  hs_texture(v_texCoord + vec2((offset) * (one_x), 0.0)).xyz

#pragma format R8G8B8A8_SRGB

const mat3 yiq2rgb_mat = mat3(
  1.0, 0.956, 0.6210,
  1.0, -0.2720, -0.6474,
  1.0, -1.1060, 1.7046
);

vec3 yiq2rgb(vec3 yiq) {
  return yiq * yiq2rgb_mat;
}

vec4 hs_main() {
  int taps;
  float luma_filter[33];
  float chroma_filter[33];

  if (Phases == 2) {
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

    chroma_filter[0] = 0.001384762;
    chroma_filter[1] = 0.001678312;
    chroma_filter[2] = 0.002021715;
    chroma_filter[3] = 0.002420562;
    chroma_filter[4] = 0.002880460;
    chroma_filter[5] = 0.003406879;
    chroma_filter[6] = 0.004004985;
    chroma_filter[7] = 0.004679445;
    chroma_filter[8] = 0.005434218;
    chroma_filter[9] = 0.006272332;
    chroma_filter[10] = 0.007195654;
    chroma_filter[11] = 0.008204665;
    chroma_filter[12] = 0.009298238;
    chroma_filter[13] = 0.010473450;
    chroma_filter[14] = 0.011725413;
    chroma_filter[15] = 0.013047155;
    chroma_filter[16] = 0.014429548;
    chroma_filter[17] = 0.015861306;
    chroma_filter[18] = 0.017329037;
    chroma_filter[19] = 0.018817382;
    chroma_filter[20] = 0.020309220;
    chroma_filter[21] = 0.021785952;
    chroma_filter[22] = 0.023227857;
    chroma_filter[23] = 0.024614500;
    chroma_filter[24] = 0.025925203;
    chroma_filter[25] = 0.027139546;
    chroma_filter[26] = 0.028237893;
    chroma_filter[27] = 0.029201910;
    chroma_filter[28] = 0.030015081;
    chroma_filter[29] = 0.030663170;
    chroma_filter[30] = 0.031134640;
    chroma_filter[31] = 0.031420995;
    chroma_filter[32] = 0.031517031;
  } else {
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
  }

  float one_x = 1.0 / u_inputSize.x;
  vec3 signal = vec3(0.0);

  for (int i = 0; i < taps; i++) {
    float offset = float(i);

    vec3 sums = fetch_offset(offset - float(taps), one_x) +
                fetch_offset(float(taps) - offset, one_x);

    signal += sums * vec3(luma_filter[i], chroma_filter[i], chroma_filter[i]);
  }

  signal += hs_texture(v_texCoord).xyz *
            vec3(luma_filter[taps], chroma_filter[taps], chroma_filter[taps]);

  vec3 rgb = yiq2rgb(signal);
  return vec4(pow(rgb, vec3(CrtGamma / MonitorGamma)), 1.0);
}