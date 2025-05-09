#ifndef CORE
#  define out varying

#  ifdef VERTEX
#    define in attribute
#  else
#    define in varying
#  endif

#  define texture texture2D
#endif

#ifndef LEGACY
precision highp float;
#endif

uniform vec2 u_originalSize;
uniform vec2 u_sourceSize;
uniform vec2 u_outputSize;
uniform mat4 u_mvp;
uniform vec4 u_overscan;
uniform sampler2D u_source;
uniform float u_opacity;

#ifdef VERTEX

in vec2 position;
in vec2 texCoord;

out vec2 v_texCoord;

void main() {
  vec2 origin, size;

  if (u_overscan.x > 0.5 || u_overscan.y > 0.5 || u_overscan.z > 0.5 || u_overscan.w > 0.5) {
    origin = floor(u_overscan.xy * u_sourceSize / u_originalSize);
    size = ceil((u_originalSize - u_overscan.xy - u_overscan.zw) * u_sourceSize / u_originalSize);
  } else {
    origin = vec2(0.0);
    size = u_sourceSize;
  }

  v_texCoord = (origin + texCoord * size) / u_sourceSize;

  gl_Position = u_mvp * vec4(position, 0.0, 1.0);
}

#else // FRAGMENT

in vec2 v_texCoord;

#ifdef CORE
out vec4 outputColor;
#else
#define outputColor gl_FragColor
#endif

void main() {
  outputColor = vec4(texture(u_source, v_texCoord).rgb, 1.0) * u_opacity;
}

#endif