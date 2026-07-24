uniform int u_deinterlacingMode;
uniform bool u_blendFrames;

#define WEAVE 0
#define BOB 1
#define LINEAR 2
#define MEAN 3
#define BLEND 4
#define ODD_ONLY 5
#define EVEN_ONLY 6

vec4 getField(int which, float scanlineOffset) {
  vec2 uv = v_texCoord;

  uv.y += (float(which) - 1.0) * u_sourceSize.w * 2.0;
  uv.y += scanlineOffset * u_outputSize.w;

  uv.y = clamp((uv.y + float(which)) * 0.5, 0.0, 1.0);
  uv.y = (floor(uv.y * u_sourceSize.y) + 0.5) * u_sourceSize.w;

  return texture(u_source, uv);
}

vec4 mixLinear(vec4 color1, vec4 color2, float t) {
  color1.rgb = color1.rgb * color1.rgb;
  color2.rgb = color2.rgb * color2.rgb;

  vec4 ret = mix(color1, color2, t);

  ret.rgb = sqrt(ret.rgb);

  return ret;
}

vec4 hs_main() {
  if (u_interlaced) {
    if (u_deinterlacingMode == WEAVE) {
      float line = floor(v_texCoord.y * u_sourceSize.y) + 0.1;

      return getField(int(mod(line, 2.0)), 0.0);
    }

    if (u_deinterlacingMode == BOB)
      return getField(u_dominantField, 0.0);

    if (u_deinterlacingMode == LINEAR) {
      float line = floor(v_texCoord.y * u_sourceSize.y) + 0.1;

      if (int(mod(line, 2.0)) == u_dominantField)
        return getField(u_dominantField, 0.0);
      else
        return mixLinear(getField(u_dominantField, 1.0), getField(u_dominantField, -1.0), 0.5);
    }

    if (u_deinterlacingMode == MEAN)
      return mixLinear(getField(FIELD_ODD, 0.0), getField(FIELD_EVEN, 0.0), 0.5);

    if (u_deinterlacingMode == BLEND)
      return mixLinear(getField(FIELD_ODD, 1.0), getField(FIELD_EVEN, -1.0), 0.5);

    if (u_deinterlacingMode == ODD_ONLY)
      return getField(FIELD_ODD, 0.0);

    if (u_deinterlacingMode == EVEN_ONLY)
      return getField(FIELD_EVEN, 0.0);
  }

  if (u_blendFrames) {
    return mixLinear(
      texture(u_source, v_texCoord),
      texture(u_history1, v_texCoord),
      0.5 //v_texCoord.x > 0.5 ? 1.0 : 0.0
    );
  }

  return texture(u_source, v_texCoord);
}