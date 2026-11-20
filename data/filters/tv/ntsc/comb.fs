#include "defs.inc"
#include "yuv.inc"

uniform bool CombFilter;

in vec2 dx;
in vec2 dy;
in float chromaGain;

#define LUMA_THRESHOLD 0.1
#define CHROMA_THRESHOLD 0.5

float getPhase(vec2 uv) {
  if (uv.x == 0.0 && uv.y == 0.0)
    return -1000.0;
  else if (uv.x == 0.0)
    return PI * 0.5 * sign(uv.y);
  else
    return atan(uv.y, uv.x);
}

vec3 getError(vec3 yuv1, vec3 yuv2) {
  vec2 polar1 = vec2(length(yuv1.yz), getPhase(yuv1.yz));
  vec2 polar2 = vec2(length(yuv2.yz), getPhase(yuv2.yz));

  if (polar1.y < -500.0 && polar2.y < -500.0)
    polar1.y = polar2.y = 0.0;
  else if (polar1.y < -500.0)
    polar2.y = polar1.x;
  else if (polar2.y < -500.0)
    polar1.y = polar2.x;

  float luma = abs(yuv1.x - yuv2.x);
  vec2 chroma = abs(polar1 - polar2);

  chroma.y = min(chroma.y, PI * 2.0 - chroma.y) / PI / 2.0;

  return vec3(luma, chroma);
}

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB) {
    // Next passes will do postprocessing in YUV
    vec3 rgb = texture(u_source, v_texCoord).rgb;

    return vec4(rgb2yuv(rgb), 0.0);
  }

  vec3 yuv = texture(u_source, v_texCoord).xyz;

  if (u_region != REGION_PAL && CombFilter && SignalType <= SIGNAL_COMPOSITE && u_colorburst.x > 0.0) {
    vec3 yuvT = texture(u_source, v_texCoord + dy).xyz;
    vec3 yuvB = texture(u_source, v_texCoord - dy).xyz;
    vec3 yuvL = texture(u_source, v_texCoord - dx).xyz;
    vec3 yuvR = texture(u_source, v_texCoord + dx).xyz;

    vec2 colorburst = texture(u_passOutputColorburst, v_texCoord).zw;

    float signal  = texture(u_passOutputSignal, v_texCoord).x;
    float signalT = texture(u_passOutputSignal, v_texCoord + dy).x;
    float signalB = texture(u_passOutputSignal, v_texCoord - dy).x;
    float signalL = texture(u_passOutputSignal, v_texCoord - dx).x;
    float signalR = texture(u_passOutputSignal, v_texCoord + dx).x;

    vec3 errorT  = getError(yuv,  yuvT);
    vec3 errorB  = getError(yuv,  yuvB);
    vec3 errorTB = getError(yuvT, yuvB);
    vec3 errorL  = getError(yuv,  yuvL);
    vec3 errorR  = getError(yuv,  yuvR);
    vec3 errorLR = getError(yuvL, yuvR);

    if (errorT.x < LUMA_THRESHOLD && errorB.x < LUMA_THRESHOLD) {
      float mixAmount;

      if (errorTB.x < 0.01)
        mixAmount = 0.5;
      else
        mixAmount = errorT.x / (errorT.x + errorB.x);

      yuv.x = mix(signal, mix(signalT, signalB, mixAmount), 0.5);
    } else if (errorL.x < LUMA_THRESHOLD && errorR.x < LUMA_THRESHOLD) {
      float mixAmount;

      if (errorLR.x < 0.01)
        mixAmount = 0.5;
      else
        mixAmount = errorL.x / (errorL.x + errorR.x);

      yuv.x = mix(signal, mix(signalL, signalR, mixAmount), 0.5);
    } else if (errorT.x < LUMA_THRESHOLD) {
      yuv.x = mix(signal, signalT, 0.5);
    } else if (errorB.x < LUMA_THRESHOLD) {
      yuv.x = mix(signal, signalB, 0.5);
    } else if (errorL.x < LUMA_THRESHOLD) {
      yuv.x = mix(signal, signalL, 0.5);
    } else if (errorR.x < LUMA_THRESHOLD) {
      yuv.x = mix(signal, signalR, 0.5);
    } else {
      // Re-modulate chroma and subtract it from luma to cancel out crosstalk
      // See https://forums.nesdev.org/viewtopic.php?p=79812#p79812
      vec2 chroma = yuv.yz * colorburst;
      yuv.x = signal - (chroma.x + chroma.y) / 2.0;
    }

    if (errorT.y < CHROMA_THRESHOLD && errorB.y < CHROMA_THRESHOLD) {
      float mixAmount;

      if (errorTB.y < 0.01)
        mixAmount = 0.5;
      else
        mixAmount = errorT.y / (errorT.y + errorB.y);

      yuv.yz = vec2(signal - mix(signalT, signalB, mixAmount));
    } else if (errorL.y < CHROMA_THRESHOLD && errorR.y < CHROMA_THRESHOLD) {
      float mixAmount;

      if (errorLR.y < 0.01)
        mixAmount = 0.5;
      else
        mixAmount = errorL.y / (errorL.y + errorR.y);

      yuv.yz = vec2(signal - mix(signalL, signalR, mixAmount));
    } else if (errorT.y < CHROMA_THRESHOLD) {
      yuv.yz = vec2(signal - signalT);
    } else if (errorB.y < CHROMA_THRESHOLD) {
      yuv.yz = vec2(signal - signalB);
    } else if (errorL.y < CHROMA_THRESHOLD) {
      yuv.yz = vec2(signal - signalL);
    } else if (errorR.y < CHROMA_THRESHOLD) {
      yuv.yz = vec2(signal - signalR);
    } else {
      yuv.yz = vec2(signal) * 2.0;
    }

    yuv.yz *= colorburst * chromaGain * 1.25;
  }

  if (u_region == REGION_PAL && SignalType <= SIGNAL_SVIDEO && u_colorburst.x > 0.0) {
    vec2 dy = vec2(0.0, u_originalSize.w);
    // Delay-line technique - remove Hanover bars by averaging chroma from
    // the current line and the one above, at the cost of reduced vertical
    // color resolution
    vec3 yuv2 = texture(u_source, v_texCoord - dy).xyz;
    yuv.yz = mix(yuv.yz, yuv2.yz, 0.5);
  }

  return vec4(yuv, 0.0);
}