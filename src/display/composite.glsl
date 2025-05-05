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
out vec2 v_origin;
out vec2 v_size;

void main() {
  vec2 origin = floor(u_overscan.xy * u_sourceSize / u_originalSize);
  vec2 size = ceil((u_originalSize - u_overscan.xy - u_overscan.zw) * u_sourceSize / u_originalSize);

  v_texCoord = (origin + texCoord * size) / u_sourceSize;
  v_origin = origin;
  v_size = size;

  gl_Position = u_mvp * vec4(position, 0.0, 1.0);
}

#else // FRAGMENT

in vec2 v_texCoord;
in vec2 v_origin;
in vec2 v_size;

#ifdef CORE
out vec4 outputColor;
#else
#define outputColor gl_FragColor
#endif

void main() {
  vec2 uv = floor(v_texCoord * u_sourceSize);

  if (uv.x < v_origin.x + 0.5 || uv.x > v_origin.x + v_size.x - 0.5 ||
      uv.y < v_origin.y + 0.5 || uv.y > v_origin.y + v_size.y - 0.5) {
    outputColor = vec4(0.0);
    return;
  }

  uv = (uv + vec2(0.5)) / u_sourceSize;

  outputColor = vec4(texture(u_source, uv).rgb, 1.0) * u_opacity;
}

#endif