#include "defs.inc"

in vec2 originalTexCoord;

#ifdef PLATFORM_IS_MEGA_DRIVE_32X
#define TAPS 2

in float taps[TAPS + 1];
#endif

vec4 getTexel(sampler2D tex, vec4 size, vec2 uv) {
  uv.x = (floor(uv.x * size.x) + 0.5) * size.z;

  return texture(tex, uv);
}

// Source: iquilezles.org/articles/texture/
vec4 getQuilez(sampler2D tex, vec4 size, vec2 uv) {
  vec4 ret = getTexel(tex, size, uv);

  uv.x = uv.x * size.x + 0.5;
  float i = floor(uv.x);
  float f = uv.x - i;
  uv.x = i + f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
  uv.x = (uv.x - 0.5) * size.z;

  ret.x = texture(tex, uv).x;

  return ret;
}

vec4 getQuilezRGB(sampler2D tex, vec4 size, vec2 uv) {
  uv.x = uv.x * size.x + 0.5;
  float i = floor(uv.x);
  float f = uv.x - i;
  uv.x = i + f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
  uv.x = (uv.x - 0.5) * size.z;

  return texture(tex, uv);
}

#ifdef PLATFORM_IS_MEGA_DRIVE_32X
vec4 getLowpass(sampler2D tex, vec4 size, vec2 uv) {
  vec4 ret = vec4(0.0);
  float sum = 0.0;

  vec2 dx = vec2(size.z, 0.0);

  for (int i = 1; i <= TAPS; i++) {
    vec4 tex1 = texture(tex, uv - dx * float(i));
    vec4 tex2 = texture(tex, uv + dx * float(i));

    ret += (tex1 + tex2) * taps[i];
    sum += taps[i] * 2.0;
  }

  ret += texture(tex, uv) * taps[0];
  sum += taps[0];

  return ret / sum;
}
#endif

vec4 getYUV(sampler2D tex, vec4 size, vec2 uv) {
  // Emulate a luma trap for platforms that have one, or use quilez filtering
  // otherwise. Not doing any filtering results in way too sharp edges.
#ifdef PLATFORM_IS_ATARI_7800
  // The first tower in Tower Toppler is blueish grey (blue + orange
  // artifacting), not yellow nor blue, the second tower is red/orange (pink +
  // orange artifacting), but the Broken Path is green even though the stripes
  // are light grey. So, we use orange/blue artifacting for color, but
  // green/magenta for grayscale. References for how it should look like:
  // - https://www.youtube.com/watch?v=qHfC0gwkW4k
  // - https://www.youtube.com/watch?v=VhROjEIFWd0
  // - https://www.atari7800.org/screenshots/Tower_Topplerscreen.htm
  if (SignalType <= SIGNAL_COMPOSITE && u_region == REGION_NTSC) {
    vec4 test = texture(u_passOutputYUV, uv);

    if (abs(test.y) < 0.01 && abs(test.z) < 0.01)
      return getQuilez(u_passOutputYUV, u_passOutputYUVSize, uv);

    vec2 dx = vec2(u_passOutputYUVSize.z * -0.425, 0.0);

    return texture(u_passOutputYUV, uv + dx);
  } else {
    return getQuilez(u_passOutputYUV, u_passOutputYUVSize, uv);
  }
#elif defined(PLATFORM_IS_ATARI_2600)
  return getQuilez(u_passOutputYUV, u_passOutputYUVSize, uv);
#elif defined(PLATFORM_IS_MASTER_SYSTEM) || defined(PLATFORM_IS_SG1000)
  return getQuilez(u_passOutputYUV, u_passOutputYUVSize, uv);
#elif defined(PLATFORM_IS_NES)
  return getQuilez(u_passOutputYUV, u_passOutputYUVSize, uv);
#elif defined(PLATFORM_IS_PC_ENGINE)
  return getQuilez(u_passOutputYUV, u_passOutputYUVSize, uv);
#elif defined(PLATFORM_IS_MEGA_DRIVE_32X)
  return getLowpass(u_passOutputYUV, u_passOutputYUVSize, uv);
#else
  // Mega Drive:
  // https://www.youtube.com/watch?v=j-G02cjXpZ0
  // https://nerdlypleasures.blogspot.com/2015/03/the-case-for-composite.html
  // https://www.chrismcovell.com/gotRGB/rgb_compare2.html
  // 32X:
  // https://www.youtube.com/watch?v=akqTMnm1v54
  // https://www.youtube.com/watch?v=RH_TcjpKdqo
  // Saturn:
  // https://youtu.be/f_OchOV_WDg?si=HYe6NeWTB96GkkGk&t=1150
  // Ideally also needs a comb filter
  return texture(u_passOutputYUV, uv);
#endif
}

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB)
    return getQuilezRGB(u_passOutputYUV, u_passOutputYUVSize, v_texCoord);

  vec3 yuv = getYUV(u_passOutputYUV, u_passOutputYUVSize, v_texCoord).xyz;
  vec2 colorburst = texture(u_passOutputColorburst, originalTexCoord).xy;

  if (SignalType <= SIGNAL_COMPOSITE) {
    float signal = dot(yuv, vec3(1.0, colorburst));

    return vec4(signal, 0.0, 0.0, 0.0);
  }

  if (SignalType == SIGNAL_SVIDEO) {
    float luma = yuv.x;
    float chroma = dot(yuv.yz, colorburst);

    return vec4(luma, chroma, 0.0, 0.0);
  }
}