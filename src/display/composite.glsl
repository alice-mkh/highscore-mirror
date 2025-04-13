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

void main() {
  v_texCoord = texCoord;

  gl_Position = u_mvp * vec4(position, 0.0, 1.0);
}

#else // FRAGMENT

in vec2 v_texCoord;

#ifdef CORE
out vec4 outputColor;
#endif

uniform sampler2D u_source;
uniform float u_opacity;

void main() {
#ifdef CORE
  outputColor = texture(u_source, v_texCoord) * u_opacity;
#else
  gl_FragColor = texture(u_source, v_texCoord) * u_opacity;
#endif
}

#endif