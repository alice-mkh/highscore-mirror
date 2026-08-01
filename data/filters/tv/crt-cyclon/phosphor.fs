uniform float BlendStrength;

vec4 hs_main() {
  vec3 current = texture(u_source0, v_texCoord).rgb;

  if (u_interlaced || u_blendFrames) {
    vec3 previous = texture(u_source1, v_texCoord).rgb;
    float strength = u_blendFrames ? 1.0 : BlendStrength;

    current = mix(current, previous, strength * 0.5);
  }

  return vec4(current, 1.0);
}