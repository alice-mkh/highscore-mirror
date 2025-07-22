// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

uniform int SignalType;
uniform float Brightness;
uniform float Contrast;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_COMPONENT 2

#define GAMMA 1.1333

#define PI 3.14159265

const mat3 yiq_mat = mat3(
  0.2989,  0.5870,  0.1140,
  0.5959, -0.2744, -0.3216,
  0.2115, -0.5229,  0.3114
);

vec3 rgb2yiq(vec3 rgb) {
  return rgb * yiq_mat;
}

vec3 rotate_hue(vec3 yuv, float angle) {
  mat3 rotate_mat = mat3(
    1.0,  0.0,        0.0,
    0.0, -sin(angle), cos(angle),
    0.0,  cos(angle), sin(angle)
  );

  return yuv * rotate_mat;
}

vec3 get_yuv(vec2 uv) {
  float brightness = (Brightness - 1.0) * 0.5;
  float contrast = (Contrast + 1.0) * 0.5;

  vec3 rgb = texture(u_source, uv).rgb;
  rgb = pow(rgb, vec3(GAMMA)) * contrast + brightness;
  vec3 yuv = rgb2yiq(rgb);

  if (u_region == REGION_PAL || SignalType == SIGNAL_COMPONENT)
    yuv = rotate_hue(yuv, 33.0 * PI / 180.0);

  return yuv;
}

vec4 hs_main() {
  vec3 col = get_yuv(v_texCoord);

  // Atari 7800's 320 mode is weird and it still outputs 160 pixels, but can
  // toggle luma in the middle. If one half of the pixel is black, we still need
  // to have the same chroma as in the other pixel for it
  if (u_platform == PLATFORM_ATARI_7800 && SignalType <= SIGNAL_SVIDEO) {
    float column1 = floor(v_texCoord.x * u_sourceSize.x / 2.0) * 2.0 + 0.5;
    float column2 = column1 + 1.0;

    vec3 col1 = get_yuv(vec2(column1 * u_sourceSize.z, v_texCoord.y));
    vec3 col2 = get_yuv(vec2(column2 * u_sourceSize.z, v_texCoord.y));

    bool has_luma1 = col1.x > 0.05;
    bool has_luma2 = col2.x > 0.05;

    if (has_luma1 && !has_luma2)
      col.yz = col1.yz;
    else if (has_luma2 && !has_luma1)
      col.yz = col2.yz;
  }

  return vec4(col, 0.0);
}