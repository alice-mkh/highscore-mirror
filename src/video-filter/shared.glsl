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
precision highp int;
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
uniform int u_platform;
uniform int u_region;
uniform vec4 u_overscan;
uniform bool u_cropOverscan;
uniform vec3 u_colorburst;
uniform float u_audioLevel;

uniform bool u_interlaced;
uniform int u_field;

#ifdef DEINTERLACING

uniform bool u_blendFrames;

#define u_source0 u_source
#define u_source0Size u_sourceSize

#endif

#ifdef HANDLE_BLUR
uniform bool u_blurred;
#endif

#define FIELD_ODD 0
#define FIELD_EVEN 1

#define REGION_UNKNOWN 0
#define REGION_NTSC 1
#define REGION_PAL 2

#define PLATFORM_ATARI_2600 0
#define PLATFORM_ATARI_7800 1
#define PLATFORM_ATARI_LYNX 2
#define PLATFORM_GAME_BOY 3
#define PLATFORM_GAME_BOY_POCKET 4
#define PLATFORM_GAME_BOY_LIGHT 5
#define PLATFORM_GAME_BOY_COLOR 6
#define PLATFORM_GAME_BOY_ADVANCE 7
#define PLATFORM_GAME_BOY_ADVANCE_AGS101 8
#define PLATFORM_GAME_BOY_ADVANCE_DARK 9
#define PLATFORM_GAME_GEAR 10
#define PLATFORM_MASTER_SYSTEM 11
#define PLATFORM_MEGA_DRIVE 12
#define PLATFORM_MEGA_DRIVE_32X 13
#define PLATFORM_NEO_GEO_POCKET 14
#define PLATFORM_NEO_GEO_POCKET_COLOR 15
#define PLATFORM_NES 16
#define PLATFORM_NINTENDO_64 17
#define PLATFORM_NINTENDO_DS 18
#define PLATFORM_NINTENDO_DS_LITE 19
#define PLATFORM_PC_ENGINE 20
#define PLATFORM_PLAYSTATION 21
#define PLATFORM_SEGA_SATURN 22
#define PLATFORM_SG1000 23
#define PLATFORM_SUPER_NES 24
#define PLATFORM_VIRTUAL_BOY 25
#define PLATFORM_WONDERSWAN 26
#define PLATFORM_WONDERSWAN_COLOR 27
#define PLATFORM_UNKNOWN -1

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