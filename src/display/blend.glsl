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

void main() {
  v_texCoord = texCoord;

  gl_Position = vec4(position * 2.0 - 1.0, 0.0, 1.0);
}

#else // FRAGMENT

in vec2 v_texCoord;

#ifdef CORE
out vec4 outputColor;
#else
#define outputColor gl_FragColor
#endif

uniform sampler2D u_frame1;
uniform sampler2D u_frame2;

void main() {
  vec4 color1 = texture(u_frame1, v_texCoord);
  vec4 color2 = texture(u_frame2, v_texCoord);

  color1.rgb *= color1.rgb;
  color2.rgb *= color2.rgb;

  outputColor = mix(color1, color2, 0.5);

  outputColor.rgb = sqrt(outputColor.rgb);
}

#endif