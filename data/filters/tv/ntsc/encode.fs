#include "defs.inc"

in vec2 originalTexCoord;

#if defined(PLATFORM_IS_MEGA_DRIVE) || defined(PLATFORM_IS_MEGA_DRIVE_32X) || defined(PLATFORM_IS_SEGA_SATURN)
#define TAPS 2

in vec2 taps[TAPS + 1];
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

#if defined(PLATFORM_IS_MEGA_DRIVE) || defined(PLATFORM_IS_MEGA_DRIVE_32X) || defined(PLATFORM_IS_SEGA_SATURN)
vec4 getLowpass(sampler2D tex, vec4 size, vec2 uv) {
  vec3 ret = vec3(0.0);
  vec2 sum = vec2(0.0);

  vec2 dx = vec2(size.z, 0.0);

  for (int i = 1; i <= TAPS; i++) {
    vec3 tex1 = texture(tex, uv - dx * float(i)).xyz;
    vec3 tex2 = texture(tex, uv + dx * float(i)).xyz;

    ret += (tex1 + tex2) * taps[i].xyy;
    sum += taps[i] * 2.0;
  }

  vec4 t = texture(tex, uv);

  ret += t.xyz * taps[0].xyy;
  sum += taps[0];

  return vec4(ret / sum.xyy, t.w);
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
#elif defined(PLATFORM_IS_MEGA_DRIVE) || defined(PLATFORM_IS_MEGA_DRIVE_32X) || defined(PLATFORM_IS_SEGA_SATURN)
  return getLowpass(u_passOutputYUV, u_passOutputYUVSize, uv);
#else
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