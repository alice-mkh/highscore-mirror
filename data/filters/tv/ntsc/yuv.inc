// https://en.wikipedia.org/wiki/YIQ#FCC_NTSC_Standard_(SMPTE_C)

mat3 rgb_to_yiq = mat3(
  0.3,    0.59,    0.11,
  0.599, -0.2773, -0.3217,
  0.213, -0.5251,  0.3121
);

mat3 yiq_to_rgb = mat3(
  1.0,  0.946882,  0.623557,
  1.0, -0.274788, -0.635691,
  1.0, -1.108545,  1.709007
);

// https://en.wikipedia.org/wiki/Y%E2%80%B2UV#SDTV_with_BT.470

mat3 rgb_to_yuv = mat3(
  0.299,    0.587,    0.114,
 -0.14713, -0.28886,  0.436,
  0.615,   -0.51499, -0.10001
);

mat3 yuv_to_rgb = mat3(
  1.0,  0.0,      1.13983,
  1.0, -0.39465, -0.58060,
  1.0,  2.03211,  0.0
);

// Sony CXA2025AS US matrices
// TODO: We may want to have this as a setting later, they are very vibrant

/*
mat3 yiq_to_rgb_cxa2025as_us = mat3(
  1.0,  1.63,   0.317,
  1.0, -0.378, -0.466,
  1.0, -1.089,  1.677
);

mat3 yuv_to_rgb_cxa2025as_us = mat3(
  1.0, -0.622,  1.54,
  1.0, -0.185, -0.57,
  1.0,  1.999,  0.0
);
*/

#define USE_YUV (u_region == REGION_PAL || SignalType == SIGNAL_RGB)

vec3 rgb2yuv(vec3 rgb) {
  return rgb * (USE_YUV ? rgb_to_yuv : rgb_to_yiq);
}

vec3 yuv2rgb(vec3 yuv) {
  return yuv * (USE_YUV ? yuv_to_rgb : yiq_to_rgb);
}