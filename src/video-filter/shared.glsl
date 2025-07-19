#ifndef CORE
#  define out varying

#  ifdef VERTEX
#    define in attribute
#  else
#    define in varying
#  endif

#  define texture texture2D
#endif

#if !defined(LEGACY)
precision highp float;
#endif

uniform sampler2D u_original;
uniform vec4 u_originalSize;

uniform sampler2D u_source;
uniform vec4 u_sourceSize;

uniform vec4 u_outputSize;
uniform vec4 u_viewportSize;
uniform int u_phase;
uniform float u_aspectRatio;
uniform float u_rotationAngle;
uniform float u_scaleFactor;
uniform int u_region;
uniform vec4 u_overscan;
uniform bool u_interlaced;
uniform int u_dominantField;
uniform int u_colorburstPhase;

#define REGION_UNKNOWN 0
#define REGION_NTSC 1
#define REGION_PAL 2

#define FIELD_ODD 0
#define FIELD_EVEN 1

#ifdef VERTEX

in vec2 position;
in vec2 texCoord;

out vec2 v_texCoord;

uniform mat4 u_mvp;

void hs_main();

void main() {
  v_texCoord = texCoord;

  gl_Position = u_mvp * vec4(position, 0, 1);

  hs_main();
}

#else // FRAGMENT

in vec2 v_texCoord;

#ifdef CORE
out vec4 outputColor;
#else
#define outputColor gl_FragColor
#endif

vec4 hs_main();

void main() {
  outputColor = hs_main();
}

#endif