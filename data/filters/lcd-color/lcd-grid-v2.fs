uniform float BlackLevel;   // 0.05
uniform float Ambient;      // 0.0

in float gamma;
in float outGamma;
in float gain;
in float bgr;
in mat3 colorMatrix;

#define fetch_offset(coord) (pow(vec3(gain) * get_texel(coord).rgb + vec3(BlackLevel), vec3(gamma)) + vec3(Ambient))

vec4 get_texel(vec2 coord)
{
    return texture(u_passOutputRef, (coord + vec2(0.5, 0.5)) * u_passOutputRefSize.zw);
}

vec4 hs_main()
{
  vec2 tli = floor(v_texCoord * u_passOutputRefSize.xy - vec2(0.4999));

  vec3 lcol = texture(u_passOutputHorizontal, vec2(v_texCoord.x, 0.25)).xyz;
  vec3 rcol = texture(u_passOutputHorizontal, vec2(v_texCoord.x, 0.75)).xyz;

  if (bgr > 0.5) {
      lcol.rgb = lcol.bgr;
      rcol.rgb = rcol.bgr;
  }

  vec2 tbcol = texture(u_passOutputVertical, vec2(0.5, v_texCoord.y)).xy;
  vec3 tcol = vec3(tbcol.x);
  vec3 bcol = vec3(tbcol.y);

  vec3 topLeftColor     = fetch_offset(tli + vec2(0,0)) * lcol * tcol;
  vec3 bottomRightColor = fetch_offset(tli + vec2(1,1)) * rcol * bcol;
  vec3 bottomLeftColor  = fetch_offset(tli + vec2(0,1)) * lcol * bcol;
  vec3 topRightColor    = fetch_offset(tli + vec2(1,0)) * rcol * tcol;

  vec3 averageColor = topLeftColor + bottomRightColor + bottomLeftColor + topRightColor;

  averageColor *= colorMatrix;

  return vec4(pow(averageColor, vec3(1.0/outGamma)),1.0);
}