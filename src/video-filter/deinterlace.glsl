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

  if (which == u_field)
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

vec4 getWeave() {
  float line = floor(v_texCoord.y * u_outputSize.y) + 0.1;

  return getField(int(mod(line, 2.0)), 0.0);
}

vec4 getSingle(int which) {
  return getField(which, 0.0);
}

vec4 getInterpolated(int which) {
  float line = floor(v_texCoord.y * u_outputSize.y) + 0.1;

  if (int(mod(line, 2.0)) == which)
    return getField(which, 0.0);
  else
    return mixLinear(getField(which, 1.0), getField(which, -1.0), 0.5);
}

vec4 hs_main() {
  if (u_interlaced) {
#if DEINTERLACING_MODE == WEAVE
      return getWeave();
#elif DEINTERLACING_MODE == BOB
      return getSingle(u_field);
#elif DEINTERLACING_MODE == LINEAR
      return getInterpolated(u_field);
#elif DEINTERLACING_MODE == MEAN
      return mixLinear(getSingle(FIELD_ODD), getSingle(FIELD_EVEN), 0.5);
#elif DEINTERLACING_MODE == BLEND
      return mixLinear(getInterpolated(FIELD_ODD), getInterpolated(FIELD_EVEN), 0.5);
#elif DEINTERLACING_MODE == ODD_ONLY
      return getSingle(FIELD_ODD);
#elif DEINTERLACING_MODE == EVEN_ONLY
      return getSingle(FIELD_EVEN);
#endif
  }

  if (u_blendFrames)
    return mixLinear(texture(u_source0, v_texCoord), texture(u_source1, v_texCoord), 0.5);

  return texture(u_source, v_texCoord);
}