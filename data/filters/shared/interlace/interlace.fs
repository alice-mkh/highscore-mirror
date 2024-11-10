uniform float BlendStrength;

in float interlacedHeight;

vec4 hs_main() {
  if (interlacedHeight < 0.0)
    return texture(u_source, v_texCoord);

  vec2 uv1 = v_texCoord;
  vec2 uv2 = v_texCoord;

  float offset1 = (u_phase == 1) ? 1.0 : 0.0;
  float offset2 = (u_phase == 1) ? 0.0 : 1.0;

  uv1.y = (floor(uv1.y * (u_sourceSize.y - 1.0) + 0.5) * 2.0 + offset1) / u_sourceSize.y;
  uv2.y = (floor(uv2.y * (u_history1Size.y - 1.0) + 0.5) * 2.0 + offset2) / u_history1Size.y;

  return mix(texture(u_source, uv1), texture(u_history1, uv2), BlendStrength * 0.5);
}