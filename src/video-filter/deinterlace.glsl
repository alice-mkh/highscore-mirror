uniform int u_deinterlacingMode;

#define WEAVE 0
#define BOB 1
#define LINEAR 2
#define MEAN 3
#define BLEND 4
#define ODD_ONLY 5
#define EVEN_ONLY 6

vec4 getField(int which, float scanlineOffset) {
  vec2 uv = v_texCoord;

  uv += vec2(0.0, scanlineOffset * u_outputSize.w);

  if (which == u_dominantField)
    return texture(u_source0, uv);
  else
    return texture(u_source1, uv);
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
      float line = floor(v_texCoord.y * u_outputSize.y) + 0.1;

      return getField(int(mod(line, 2.0)), 0.0);
    }

    if (u_deinterlacingMode == BOB)
      return texture(u_source0, v_texCoord);

    if (u_deinterlacingMode == LINEAR) {
      float line = floor(v_texCoord.y * u_outputSize.y) + 0.1;

      if (int(mod(line, 2.0)) == u_dominantField)
        return texture(u_source0, v_texCoord);
      else
        return mixLinear(getField(u_dominantField, 1.0), getField(u_dominantField, -1.0), 0.5);
    }

    if (u_deinterlacingMode == MEAN) {
      return mixLinear(texture(u_source0, v_texCoord), texture(u_source1, v_texCoord), 0.5);
    }

    if (u_deinterlacingMode == BLEND)
      return mixLinear(getField(FIELD_ODD, 1.0), getField(FIELD_EVEN, -1.0), 0.5);

    if (u_deinterlacingMode == ODD_ONLY)
      return getField(FIELD_ODD, 0.0);

    if (u_deinterlacingMode == EVEN_ONLY)
      return getField(FIELD_EVEN, 0.0);
  }

  if (u_blendFrames) {
    return mixLinear(texture(u_source0, v_texCoord), texture(u_source1, v_texCoord), 0.5);
  }

  return texture(u_source, v_texCoord);
}