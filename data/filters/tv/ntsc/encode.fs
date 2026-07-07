// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

#include "defs.inc"
#include "noise.inc"

in vec2 originalTexCoord;

vec4 getTexel(sampler2D tex, vec4 size, vec2 uv) {
  uv.x = (floor(uv.x * size.x) + 0.5) * size.z;

  return texture(tex, uv);
}

vec4 getBlend(sampler2D tex, vec4 size, vec2 uv) {
  vec2 dx = vec2(size.z * 0.5, 0.0);

  // Leave a bit of rainbowing for MD and Saturn, remove it entirely for 32X
  float yStrength = (u_platform == PLATFORM_MEGA_DRIVE_32X) ? 0.5 : 0.6;

  return mix(
    getTexel(tex, size, uv - dx),
    getTexel(tex, size, uv + dx),
    vec4(yStrength, 0.5, 0.5, 0.5)
  );
}

vec4 getYUV(sampler2D tex, vec4 size, vec2 uv) {
  if (SignalType <= SIGNAL_COMPOSITE) {
    // Reduce artifacting when using composite for some platforms. Some of them
    // likely do some preprocessing, but for the large part this is just a
    // workaround for imprecise Y/C separation resulting in more artifacting
    // than it would be otherwise + some effects require a comb filter

    // The first tower in Tower Toppler is blueish grey (blue + orange
    // artifacting), not yellow nor blue, the second tower is red/orange (pink +
    // orange artifacting), but the Broken Path is green even though the stripes
    // are light grey. So, we use orange/blue artifacting for color, but
    // green/magenta for grayscale. References for how it should look like:
    // - https://www.youtube.com/watch?v=qHfC0gwkW4k
    // - https://www.youtube.com/watch?v=VhROjEIFWd0
    // - https://www.atari7800.org/screenshots/Tower_Topplerscreen.htm
    if (u_platform == PLATFORM_ATARI_7800 && u_region == REGION_NTSC) {
      vec4 test = texture(u_passOutputYUV, uv);

      if (abs(test.y) < 0.01 && abs(test.z) < 0.01)
        return getTexel(u_passOutputYUV, u_passOutputYUVSize, uv);

      vec2 dx = vec2(u_passOutputYUVSize.z * -0.4, 0.0);

      return texture(u_passOutputYUV, uv + dx);
    }

    // Make sure rainbowing is subtle on MD, and cancelled out entirely on 32X
    // and Saturn. Sources:
    // Mega Drive:
    // https://www.youtube.com/watch?v=j-G02cjXpZ0
    // https://nerdlypleasures.blogspot.com/2015/03/the-case-for-composite.html
    // https://www.chrismcovell.com/gotRGB/rgb_compare2.html
    // 32X (??? Maybe it alternates phase between frames, but I don't know):
    // https://www.youtube.com/watch?v=akqTMnm1v54
    // Saturn (fixed properly with a comb filter):
    // https://youtu.be/f_OchOV_WDg?si=HYe6NeWTB96GkkGk&t=1150
    if (u_platform == PLATFORM_MEGA_DRIVE ||
        u_platform == PLATFORM_MEGA_DRIVE_32X ||
        u_platform == PLATFORM_SEGA_SATURN) {
      return getBlend(u_passOutputYUV, u_passOutputYUVSize, uv);
    }
  }

  return getTexel(u_passOutputYUV, u_passOutputYUVSize, uv);
}

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB)
    return getTexel(u_passOutputYUV, u_passOutputYUVSize, v_texCoord);

  vec3 yuv = getYUV(u_passOutputYUV, u_passOutputYUVSize, v_texCoord).xyz;
  vec2 colorburst = texture(u_passOutputColorburst, originalTexCoord).xy;

  if (SignalType <= SIGNAL_COMPOSITE) {
    float signal = dot(yuv, vec3(1.0, colorburst));

    if (SignalType == SIGNAL_RF)
      signal += getRFNoise(v_texCoord);

    return vec4(signal, 0.0, 0.0, 0.0);
  }

  if (SignalType == SIGNAL_SVIDEO) {
    float luma = yuv.x;
    float chroma = dot(yuv.yz, colorburst);

    return vec4(luma, chroma, 0.0, 0.0);
  }
}