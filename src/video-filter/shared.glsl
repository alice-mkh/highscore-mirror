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
precision mediump float;
#endif

uniform vec4 u_originalSize;
uniform vec4 u_inputSize;
uniform vec4 u_outputSize;
uniform vec4 u_viewportSize;
uniform int u_phase;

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
#endif

uniform sampler2D u_textures[2];
uniform int u_nTextures;
uniform float u_opacity;

vec4 hs_main();

vec4 hs_texture(vec2 uv) {
  if (u_nTextures == 2)
    return mix(texture(u_textures[0], uv), texture(u_textures[1], uv), 0.5);

  return texture(u_textures[0], uv);
}

void main() {
  vec4 result = hs_main() * u_opacity;

#ifdef CORE
  outputColor = result;
#else
  gl_FragColor = result;
#endif
}

#endif