vec4 hs_main() {
  vec2 uv = floor(v_texCoord * u_originalSize.xy) + 0.5;

  if (uv.x < u_overscan.x || uv.x > u_originalSize.x - u_overscan.z ||
      uv.y < u_overscan.y || uv.y > u_originalSize.y - u_overscan.w) {
    return vec4(0.0);
  }

  return texture(u_source, v_texCoord);
}