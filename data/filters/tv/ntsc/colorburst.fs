#include "defs.inc"
#include "noise.inc"

uniform float Tint;

in vec2 originalTexCoord;

float getColorburstPhase() {
  vec2 pos = v_texCoord * u_originalSize.xy;
  float line = pos.y;

  // Prevent rounding errors
  line *= 1.0001;

  line = floor(line + 0.25);

  float cycleLength = u_colorburst.x;
  float lineOffset = u_colorburst.y;
  float frameOffset = u_colorburst.z;

  return (pos.x / cycleLength - lineOffset * line + frameOffset) * 2.0 * PI;
}

float getVPhase() {
  float line = v_texCoord.y * u_originalSize.y + floor(u_colorburst.z);

  line = floor(line + 0.25);

  return mod(line, 2.0);
}

float getDifferentialPhaseDistortion(float luma) {
  if (u_region == REGION_PAL)
    return luma * PI / 3.0;

  return 0.0;
}

vec4 hs_main() {
  if (SignalType == SIGNAL_RGB || u_colorburst.x <= 0.0)
    return vec4(0.0);

  float phase, phaseDec;
  phase = phaseDec = getColorburstPhase();

  vec3 yuv = texture(u_source, v_texCoord).xyz;
  phase += getDifferentialPhaseDistortion(yuv.x);

  if (SignalType == SIGNAL_RF)
    phase += getRFNoise(vec2(0.0, v_texCoord.y));

  float vPhase;
  if (u_region == REGION_PAL)
    vPhase = PI * getVPhase();
  else
    vPhase = 0.0;

  if (u_region == REGION_NTSC)
    phaseDec += Tint * PI / 180.0;

  vec2 encodeChromaMod = vec2(cos(phase), sin(phase + vPhase));
  vec2 decodeChromaMod = vec2(cos(phaseDec), sin(phaseDec + vPhase));

  return vec4(encodeChromaMod, decodeChromaMod);
}