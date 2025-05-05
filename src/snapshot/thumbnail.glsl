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
precision mediump float;
#endif

#ifdef VERTEX

in vec2 position;
in vec2 texCoord;

out vec2 v_texCoord;

uniform mat4 u_mvp;

uniform vec2 u_screenPosition;
uniform vec2 u_screenSize;

uniform vec4 u_overscan;

void main() {
  vec2 origin = u_screenPosition + u_overscan.xy;
  vec2 size = u_screenSize - u_overscan.xy - u_overscan.zw;

  v_texCoord = origin + texCoord * size;

  gl_Position = u_mvp * vec4(position, 0.0, 1.0);
}

#else // FRAGMENT

in vec2 v_texCoord;

#ifdef CORE
out vec4 outputColor;
#else
#define outputColor gl_FragColor
#endif

uniform sampler2D u_source;

void main() {
  outputColor = texture(u_source, v_texCoord);
}

#endif