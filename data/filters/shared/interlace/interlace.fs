uniform float BlendStrength;

float snap_to_scanline(float y, float height, float offset) {
  float line = floor(y * height * 2.0 + 0.5) + offset + 0.5;

  if (line <= height)
    line = clamp(line, 0.0, height);
  else
    line = clamp(line - height, 0.0, height);

  return line / height;
}

vec4 hs_main() {
  if (u_interlaced) {
    vec2 uv = v_texCoord;
    float offset = uv.y > 0.5 ? 1.0 : 0.0;

    uv.y = snap_to_scanline(uv.y, u_sourceSize.y, offset);

    return texture(u_source, uv);
  }

  return texture(u_source, v_texCoord);
}