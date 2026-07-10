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
uniform bool u_correctColors;
uniform bool u_grayscale;

uniform bool u_swizzleRB;

#define OVERSCAN_KEEP 0
#define OVERSCAN_BLANK 1
#define OVERSCAN_CLAMP 2

#define FIELD_NONE -1
#define FIELD_ODD 0
#define FIELD_EVEN 1

vec4 hs_main(vec2 uv);

vec4 hs_texture(sampler2D tex, vec2 uv) {
  vec4 rgba = texture(tex, uv);

  if (u_swizzleRB)
    rgba.rb = rgba.br;

  return rgba;
}

bool is_overscan(vec2 uv, float top, float bottom) {
  return uv.x < u_screenPosition.x * u_sourceSize.x + u_overscan.x ||
         uv.x > (u_screenPosition.x + u_screenSize.x) * u_sourceSize.x - u_overscan.z ||
         uv.y < u_screenPosition.y * u_sourceSize.y + u_overscan.y + top ||
         uv.y > (u_screenPosition.y + u_screenSize.y) * u_sourceSize.y - u_overscan.w - bottom;
}

vec4 get_texel(vec2 uv, int field) {
  float top = (field == FIELD_EVEN) ? 1.0 : 0.0;
  float bottom = (field == FIELD_ODD) ? 1.0 : 0.0;

  if (is_overscan(uv, top, bottom)) {
    if (u_overscanMode == OVERSCAN_BLANK)
      return vec4(vec3(0.0), 1.0);

    if (u_overscanMode == OVERSCAN_CLAMP) {
      uv = clamp(uv,
        u_screenPosition * u_sourceSize + u_overscan.xy + vec2(0.5) + vec2(0.0, top),
        (u_screenPosition + u_screenSize) * u_sourceSize - u_overscan.zw - vec2(0.5) - vec2(0.0, bottom)
      );
    }

    // do nothing for OVERSCAN_KEEP
  }

  // Platform filter output
  vec3 color = hs_main(uv / u_sourceSize).rgb;

  if (u_grayscale) {
    float luma = 0.2989 * color.r + 0.587 * color.g + 0.114 * color.b;

    return vec4(vec3(luma), 1.0);
  }

  return vec4(color, 1.0);
}

vec4 separate_fields(vec2 uv) {
  float line = floor(uv.y * 2.0 + 0.5) + 0.5;

  if (uv.y <= u_sourceSize.y / 2.0)
    line++;

  int field = FIELD_ODD;

  if (line > u_sourceSize.y) {
    line -= u_sourceSize.y;
    field = FIELD_EVEN;
  }

  uv.y = clamp(line, 0.0, u_sourceSize.y);

  return get_texel(uv, field);
}

void main() {
  vec2 uv = floor(v_texCoord * u_sourceSize) + 0.5;

  // Separate interlaced input into 2 fields stacked on top of each other
  if (u_interlaced) {
    outputColor = separate_fields(uv);
    return;
  }

  outputColor = get_texel(uv, FIELD_NONE);
}

#endif