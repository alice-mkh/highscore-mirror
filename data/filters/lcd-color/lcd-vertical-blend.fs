// Game Gear blurs the game vertically, see:
// https://www.smspower.org/forums/18660-GameGearLCDBlurAndPossibleVariations

vec4 hs_main() {
  vec2 uv1 = v_texCoord * u_outputSize.xy * u_sourceSize.zw;
  vec2 uv2 = uv1 - vec2(0.0, u_sourceSize.w);

  return mix(texture(u_source, uv1), texture(u_source, uv2), 0.5);
}