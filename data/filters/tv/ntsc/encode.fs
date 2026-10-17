#include "defs.inc"

in vec2 originalTexCoord;

#define TAPS 4

in vec2 taps[TAPS + 1];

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

vec4 getYUV(sampler2D tex, vec4 size, vec2 uv) {
  // Emulate a luma trap for platforms that have one, or use quilez filtering
  // otherwise. Not doing any filtering results in way too sharp edges.
#if PLATFORM == PLATFORM_ATARI_7800
  // The first tower in Tower Toppler is blueish grey (blue + orange
  // artifacting), not yellow nor blue, the second tower is red/orange (pink +
  // orange artifacting), but the Broken Path is green even though the stripes
  // are light grey. So, we use orange/blue artifacting for color, but
  // green/magenta for grayscale. References for how it should look like:
  // - https://www.youtube.com/watch?v=qHfC0gwkW4k
  // - https://www.youtube.com/watch?v=VhROjEIFWd0
  // - https://www.atari7800.org/screenshots/Tower_Topplerscreen.htm
  if (SignalType <= SIGNAL_COMPOSITE && u_region == REGION_NTSC) {
    vec4 test = texture(tex, uv);

    if (abs(test.y) < 0.01 && abs(test.z) < 0.01)
      return getQuilez(tex, size, uv);

    vec2 dx = vec2(size.z * -0.425, 0.0);

    return getLowpass(tex, size, uv + dx);
  } else {
    return getQuilez(tex, size, uv);
  }
#elif PLATFORM == PLATFORM_ATARI_2600
  return getQuilez(tex, size, uv);
#elif PLATFORM == PLATFORM_MASTER_SYSTEM || PLATFORM == PLATFORM_SG1000
  return getQuilez(tex, size, uv);
#elif PLATFORM == PLATFORM_NES
  return getQuilez(tex, size, uv);
#elif PLATFORM == PLATFORM_PC_ENGINE
  return getQuilez(tex, size, uv);
#elif PLATFORM == PLATFORM_MEGA_DRIVE && MEGA_DRIVE_MODEL == MD_MODEL_1_BAD
  return getQuilez(tex, size, uv);
#elif PLATFORM == PLATFORM_MEGA_DRIVE || PLATFORM == PLATFORM_MEGA_DRIVE_32X || PLATFORM == PLATFORM_SEGA_SATURN
  return getLowpass(tex, size, uv);
#elif PLATFORM == PLATFORM_SUPER_NES
  return getLowpass(tex, size, uv);
#else
  return texture(tex, uv);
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