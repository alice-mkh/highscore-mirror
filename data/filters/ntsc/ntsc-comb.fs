vec4 hs_main() {
  vec2 uv2 = v_texCoord;
  vec4 cb = texture(u_passOutputColorburst, uv2);
  vec3 colorburst2 = cb.xyz;
  float offset = cb.w;

  vec2 uv1 = v_texCoord - vec2(u_sourceSize.z * offset, u_sourceSize.w);
  vec2 uv3 = v_texCoord + vec2(u_sourceSize.z * offset, u_sourceSize.w);

  vec3 colorburst1 = texture(u_passOutputColorburst, uv1).xyz;
  vec3 colorburst3 = texture(u_passOutputColorburst, uv3).xyz;
  vec3 yiq1 = texture(u_passOutputYIQ, uv1).xyz;
  vec3 yiq2 = texture(u_passOutputYIQ, uv2).xyz;
  vec3 yiq3 = texture(u_passOutputYIQ, uv3).xyz;

  float signal1 = dot(yiq1, vec3(1.0, colorburst1.yz));
  float signal2 = dot(yiq2, vec3(1.0, colorburst2.yz));
  float signal3 = dot(yiq2, vec3(1.0, colorburst3.yz));

  float luma = signal2 * 0.5 + signal1 * 0.25 + signal3 * 0.25;
  float chroma =  signal2 * 0.5 - signal1 * 0.25 - signal3 * 0.25;

  vec3 yiq = vec3(luma, chroma * colorburst2.yz);
  yiq.yz *= 2.0;

  return vec4(yiq, 0.0);
}