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

uniform vec2 u_screenPosition;
uniform vec2 u_screenSize;
uniform bool u_flipped;
uniform mat4 u_mvp;

void hs_main();

void main() {
  if (u_flipped)
    v_texCoord = vec2(0, 1) + vec2(1, -1) * texCoord;
  else
    v_texCoord = texCoord;

  v_texCoord = u_screenPosition + v_texCoord * u_screenSize;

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

uniform sampler2D u_source;
uniform vec2 u_sourceSize;

uniform vec2 u_screenPosition;
uniform vec2 u_screenSize;

uniform int u_overscanMode;
uniform vec4 u_overscan;

vec4 hs_main(vec2 uv);

void main() {
  vec2 uv = floor(v_texCoord * u_sourceSize) + 0.5;

  if (u_overscanMode != 0 && // keep
      uv.x < u_screenPosition.x * u_sourceSize.x + u_overscan.x ||
      uv.x > (u_screenPosition.x + u_screenSize.x) * u_sourceSize.x - u_overscan.z ||
      uv.y < u_screenPosition.y * u_sourceSize.y + u_overscan.y ||
      uv.y > (u_screenPosition.y + u_screenSize.y) * u_sourceSize.y - u_overscan.w) {
    if (u_overscanMode == 1) { // blank
      outputColor = vec4(vec3(0.0), 1.0);
      return;
    } else if (u_overscanMode == 2) { // clamp
      uv = clamp(uv,
        u_screenPosition * u_sourceSize + u_overscan.xy + vec2(0.5),
        (u_screenPosition + u_screenSize) * u_sourceSize - u_overscan.zw - vec2(0.5)
      );
    }
  }

  outputColor = vec4(hs_main(uv / u_sourceSize).rgb, 1);
}

#endif