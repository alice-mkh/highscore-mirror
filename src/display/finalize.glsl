#ifdef LEGACY
#  define out varying

#  ifdef VERTEX
#    define in attribute
#  else
#    define in varying
#  endif

#  define texture texture2D
#else
precision highp float;
precision highp int;
#endif

uniform int u_overscanMode;
uniform vec2 u_originalSize;
uniform vec2 u_sourceSize;
uniform vec2 u_outputSize;
uniform mat4 u_mvp;
uniform vec4 u_overscan;
uniform sampler2D u_source;
uniform float u_opacity;

#define OVERSCAN_KEEP 0
#define OVERSCAN_BLANK 1
#define OVERSCAN_CLAMP 2

#ifdef VERTEX

in vec2 position;
in vec2 texCoord;

out vec2 v_texCoord;
out vec2 cropStart;
out vec2 cropEnd;

void main() {
  vec2 origin, size;

  if (u_overscan.x > 0.5 || u_overscan.y > 0.5 || u_overscan.z > 0.5 || u_overscan.w > 0.5) {
    origin = floor(u_overscan.xy * u_sourceSize / u_originalSize);
    size = ceil((u_originalSize - u_overscan.xy - u_overscan.zw) * u_sourceSize / u_originalSize);

    cropStart = (u_overscan.xy + u_originalSize / u_sourceSize * vec2(1.0)) / u_originalSize;
    cropEnd = (u_originalSize - u_overscan.zw - u_originalSize / u_sourceSize * vec2(1.0)) / u_originalSize;
  } else {
    origin = vec2(0.0);
    size = u_sourceSize;

    cropStart = vec2(0.0);
    cropEnd = vec2(1.0);
  }

  v_texCoord = (origin + texCoord * size) / u_sourceSize;
  v_texCoord *= 1.0001;

  gl_Position = u_mvp * vec4(position, 0.0, 1.0);
}

#else // FRAGMENT

in vec2 v_texCoord;
in vec2 cropStart;
in vec2 cropEnd;

#ifdef LEGACY
#define outputColor gl_FragColor
#else
out vec4 outputColor;
#endif

void main() {
  vec2 uv = v_texCoord;

  if (u_overscanMode == OVERSCAN_KEEP)
    uv = clamp(uv, cropStart, cropEnd);

  outputColor = vec4(texture(u_source, uv).rgb, 1.0) * u_opacity;
}

#endif