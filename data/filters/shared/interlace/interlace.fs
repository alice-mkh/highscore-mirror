uniform float BlendStrength;

in float interlace;

float snap_to_scanline(float y, float height, float offset) {
  return (floor(y * 2.0 * height + 0.5) + offset) / height;
}

vec4 hs_main() {
  if (interlace < 0.5)
    return texture(u_source, v_texCoord);

  vec2 uv1 = v_texCoord;
  vec2 uv2 = v_texCoord;

  uv1.y = snap_to_scanline(uv1.y, u_sourceSize.y,   (u_phase == 1) ? 0.0 : 1.0);
  uv2.y = snap_to_scanline(uv2.y, u_history1Size.y, (u_phase == 1) ? 1.0 : 0.0);

  return mix(texture(u_source, uv1), texture(u_history1, uv2), BlendStrength * 0.5);
}