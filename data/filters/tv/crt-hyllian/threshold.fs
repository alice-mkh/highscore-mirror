uniform bool EnableGlow;
uniform float GlowWhitepoint; // 0.9, goes from 0.5 to 1.1
uniform float GlowRolloff; // 2.0, goes from 1.2 to 6.0

vec4 hs_main() {
  if (!EnableGlow)
    return vec4(0.0);

  vec3 color  = texture(u_source, v_texCoord).rgb;
  vec3 factor = clamp(color / GlowWhitepoint, 0.0, 1.0);

  return vec4(pow(factor, vec3(GlowRolloff)), 1.0);
}