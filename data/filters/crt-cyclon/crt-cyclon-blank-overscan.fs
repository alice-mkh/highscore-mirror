vec4 hs_main() {
  vec2 uv = floor(v_texCoord * u_sourceSize.xy) + vec2(0.5);

  vec4 overscan = u_overscan * u_sourceSize.xyxy * u_originalSize.zwzw;

  if (uv.x < overscan.x || uv.x > (u_sourceSize.x - overscan.z) ||
      uv.y < overscan.y || uv.y > (u_sourceSize.y - overscan.w)) {
    return vec4(0.0);
  }

  return texture(u_source, v_texCoord);
}