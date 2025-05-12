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

uniform bool u_interlaced;
uniform int u_dominantField;
uniform int u_deinterlacingMode;

#define OVERSCAN_KEEP 0
#define OVERSCAN_BLANK 1
#define OVERSCAN_CLAMP 2

#define FIELD_ODD 0
#define FIELD_EVEN 1

#define DEINTERLACING_WEAVE 0
#define DEINTERLACING_STACK 1

vec4 hs_main(vec2 uv);

bool is_overscan(vec2 uv) {
  return uv.x < u_screenPosition.x * u_sourceSize.x + u_overscan.x ||
         uv.x > (u_screenPosition.x + u_screenSize.x) * u_sourceSize.x - u_overscan.z ||
         uv.y < u_screenPosition.y * u_sourceSize.y + u_overscan.y ||
         uv.y > (u_screenPosition.y + u_screenSize.y) * u_sourceSize.y - u_overscan.w;
}

vec4 get_texel(vec2 uv) {
  if (is_overscan(uv)) {
    // do nothing for OVERSCAN_KEEP

    if (u_overscanMode == OVERSCAN_BLANK)
      return vec4(vec3(0.0), 1.0);

    if (u_overscanMode == OVERSCAN_CLAMP) {
      uv = clamp(uv,
        u_screenPosition * u_sourceSize + u_overscan.xy + vec2(0.5),
        (u_screenPosition + u_screenSize) * u_sourceSize - u_overscan.zw - vec2(0.5)
      );
    }
  }

  // Platform filter output
  vec3 color = hs_main(uv / u_sourceSize).rgb;

  return vec4(color, 1.0);
}

vec4 deinterlace_stack(vec2 uv) {
  float line = floor(uv.y * 2.0 + 0.5) + 0.5;

  if (uv.y <= u_sourceSize.y / 2.0)
    line++;

  if (line > u_sourceSize.y)
    line -= u_sourceSize.y;

  uv.y = clamp(line, 0.0, u_sourceSize.y);

  return get_texel(uv);
}

void main() {
  vec2 uv = floor(v_texCoord * u_sourceSize) + 0.5;

  // Deinterlace
  if (u_interlaced) {
    // Do nothing for DEINTERLACING_WEAVE as this is our input

    if (u_deinterlacingMode == DEINTERLACING_STACK) {
      outputColor = deinterlace_stack(uv);
      return;
    }
  }

  outputColor = get_texel(uv);
}

#endif