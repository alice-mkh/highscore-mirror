uniform bool EnableGlow;
uniform float GlowRadius; // 4.0, goes from 2.0 to 4.0

vec3 get_bloom(sampler2D src, vec2 tex, vec2 dxy) {
  vec3 bloom = vec3(0.0);

  bloom += 0.001234403 * texture(src, tex - 4.0 * dxy).rgb;
  bloom += 0.014304688 * texture(src, tex - 3.0 * dxy).rgb;
  bloom += 0.082317798 * texture(src, tex - 2.0 * dxy).rgb;
  bloom += 0.235235546 * texture(src, tex -       dxy).rgb;
  bloom += 0.33381513  * texture(src, tex            ).rgb;
  bloom += 0.235235546 * texture(src, tex +       dxy).rgb;
  bloom += 0.082317798 * texture(src, tex + 2.0 * dxy).rgb;
  bloom += 0.014304688 * texture(src, tex + 3.0 * dxy).rgb;
  bloom += 0.001234403 * texture(src, tex + 4.0 * dxy).rgb;

  return bloom;
}

vec4 hs_main() {
  if (!EnableGlow)
    return vec4(0.0);

  vec2 dx = vec2(GlowRadius * u_sourceSize.z, 0.0); // Mipmapped TODO

  vec3 bloom = get_bloom(u_source, v_texCoord, dx);

  return vec4(bloom, 1.0);
}