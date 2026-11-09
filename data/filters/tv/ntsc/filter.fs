#include "defs.inc"
#include "yuv.inc"
#include "scale.inc"

uniform bool CombFilter;

#define LUMA_THRESHOLD 0.1
#define CHROMA_THRESHOLD 0.5

float getOffset() {
  float lineOffset = u_colorburst.y;

  float offsetBase = abs(lineOffset);

  if (offsetBase < 0.01)
    return -2.0; // or 2.0, either works

  if (offsetBase < 0.11)
    return -2.0 * sign(lineOffset);

  if (offsetBase < 0.41)
    return -1.0 * sign(lineOffset);

  return 0.0;
}

float safeAtan(vec2 xy) {
  if (xy.x == 0.0)
    return PI * 0.5 * sign(xy.y);
  else
    return atan(xy.y, xy.x);
}

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB) {
    // Next passes will do postprocessing in YUV
    vec3 rgb = texture(u_source, v_texCoord).rgb;

    return vec4(rgb2yuv(rgb), 0.0);
  }

  vec3 yuv = texture(u_source, v_texCoord).xyz;

  if (u_region != REGION_PAL && CombFilter && SignalType <= SIGNAL_COMPOSITE && u_colorburst.x > 0.0) {
    vec2 dx = u_sourceSize.zw * vec2(2.0, 0.0);
    vec2 dy = u_sourceSize.zw * vec2(getOffset(), 1.0);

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

    float lumaErrorT = abs(yuv.x - yuvT.x);
    float lumaErrorB = abs(yuv.x - yuvB.x);
    float lumaErrorTB = abs(yuvT.x - yuvB.x);
    float lumaErrorL = abs(yuv.x - yuvL.x);
    float lumaErrorR = abs(yuv.x - yuvR.x);
    float lumaErrorLR = abs(yuvL.x - yuvR.x);

    float chromaMag  = length(yuv.yz);
    float chromaMagT = length(yuvT.yz);
    float chromaMagB = length(yuvB.yz);
    float chromaMagL = length(yuvL.yz);
    float chromaMagR = length(yuvR.yz);

    float chromaErrorT = abs(chromaMag - chromaMagT);
    float chromaErrorB = abs(chromaMag - chromaMagB);
    float chromaErrorTB = abs(chromaMagT - chromaMagB);
    float chromaErrorL = abs(chromaMag - chromaMagL);
    float chromaErrorR = abs(chromaMag - chromaMagR);
    float chromaErrorLR = abs(chromaMagL - chromaMagR);

    if (lumaErrorT < LUMA_THRESHOLD && lumaErrorB < LUMA_THRESHOLD) {
      float mixAmount;

      if (lumaErrorTB < 0.01)
        mixAmount = 0.5;
      else
        mixAmount = lumaErrorT / (lumaErrorT + lumaErrorB);

      yuv.x = mix(signal, mix(signalT, signalB, mixAmount), 0.5);
    } else if (lumaErrorL < LUMA_THRESHOLD && lumaErrorR < LUMA_THRESHOLD) {
      float mixAmount;

      if (lumaErrorLR < 0.01)
        mixAmount = 0.5;
      else
        mixAmount = lumaErrorL / (lumaErrorL + lumaErrorR);

      yuv.x = mix(signal, mix(signalL, signalR, mixAmount), 0.5);
    } else if (lumaErrorT < LUMA_THRESHOLD) {
      yuv.x = mix(signal, signalT, 0.5);
    } else if (lumaErrorB < LUMA_THRESHOLD) {
      yuv.x = mix(signal, signalB, 0.5);
    } else if (lumaErrorL < LUMA_THRESHOLD) {
      yuv.x = mix(signal, signalL, 0.5);
    } else if (lumaErrorR < LUMA_THRESHOLD) {
      yuv.x = mix(signal, signalR, 0.5);
    } else {
      // Re-modulate chroma and subtract it from luma to cancel out crosstalk
      // See https://forums.nesdev.org/viewtopic.php?p=79812#p79812
      vec2 chroma = yuv.yz * colorburst;
      yuv.x = signal - (chroma.x + chroma.y) / 2.0;
    }

    if (chromaErrorT < CHROMA_THRESHOLD && chromaErrorB < CHROMA_THRESHOLD) {
      float mixAmount;

      if (chromaErrorTB < 0.01)
        mixAmount = 0.5;
      else
        mixAmount = chromaErrorT / (chromaErrorT + chromaErrorB);

      yuv.yz = vec2(signal - mix(signalT, signalB, mixAmount));
    } else if (chromaErrorL < CHROMA_THRESHOLD && chromaErrorR < CHROMA_THRESHOLD) {
      float mixAmount;

      if (chromaErrorLR < 0.01)
        mixAmount = 0.5;
      else
        mixAmount = chromaErrorL / (chromaErrorL + chromaErrorR);

      yuv.yz = vec2(signal - mix(signalL, signalR, mixAmount));
    } else if (chromaErrorT < CHROMA_THRESHOLD) {
      yuv.yz = vec2(signal - signalT);
    } else if (chromaErrorB < CHROMA_THRESHOLD) {
      yuv.yz = vec2(signal - signalB);
    } else if (chromaErrorL < CHROMA_THRESHOLD && v_texCoord.x > u_pointerPosition.x) {
      yuv.yz = vec2(signal - signalL);
    } else if (chromaErrorR < CHROMA_THRESHOLD && v_texCoord.x > u_pointerPosition.x) {
      yuv.yz = vec2(signal - signalR);
    } else {
      yuv.yz = vec2(signal) * 2.0;
    }

    float multiplier = (SignalType == SIGNAL_RF) ? 2.0 : 1.25;

    yuv.yz *= colorburst * multiplier;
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