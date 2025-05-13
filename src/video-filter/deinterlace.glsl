uniform int u_deinterlacingMode;

#define BOB 0
#define WEAVE 1
#define BLEND 2

vec4 getField(int which, float scanlineOffset) {
  vec2 uv = v_texCoord;

  uv.y += (float(which) - 1.0) * u_sourceSize.w * 2.0;
  uv.y += scanlineOffset * u_outputSize.w;

  uv.y = clamp((uv.y + float(which)) * 0.5, 0.0, 1.0);
  uv.y = (floor(uv.y * u_sourceSize.y) + 0.5) * u_sourceSize.w;

  return texture(u_source, uv);
}

vec4 hs_main() {
  if (u_interlaced) {
    if (u_deinterlacingMode == BOB)
      return getField(u_dominantField, 0.0);

    if (u_deinterlacingMode == WEAVE) {
      float line = floor(v_texCoord.y * u_sourceSize.y) + 0.1;

      return getField(int(mod(line, 2.0)), 0.0);
    }

    if (u_deinterlacingMode == BLEND)
      return mix(getField(FIELD_ODD, 1.0), getField(FIELD_EVEN, -1.0), 0.5);
  }

  return texture(u_source, v_texCoord);
}