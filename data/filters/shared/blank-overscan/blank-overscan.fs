vec4 hs_main() {
  if (u_cropOverscan) {
    vec2 uv = floor(v_texCoord * u_sourceSize.xy) + vec2(0.5);

    vec4 overscan = u_overscan * u_sourceSize.xyxy * u_originalSize.zwzw;

    if (u_interlaced) {
      float line = floor(uv.y * 2.0 + 0.5) + 0.5;

      if (uv.y <= u_sourceSize.y / 2.0)
        line++;

      if (line > u_sourceSize.y)
        line -= u_sourceSize.y;

      uv.y = clamp(line, 0.0, u_sourceSize.y);
    }

    if (uv.x < overscan.x || uv.x > (u_sourceSize.x - overscan.z) ||
        uv.y < overscan.y || uv.y > (u_sourceSize.y - overscan.w)) {
      return vec4(0.0);
    }
  }

  return texture(u_source, v_texCoord);
}