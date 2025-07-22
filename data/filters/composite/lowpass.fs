// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

#define SIZE 4

in float skipLowpass;
in float coeffs[SIZE];

vec4 hs_main() {
  if (skipLowpass > 0.5)
    return texture(u_source, v_texCoord);

  vec2 dx = vec2(u_sourceSize.z, 0.0);
  vec3 signal = vec3(0.0);
  float sum = 0.0;

  for (int i = 1; i <= SIZE; i++) {
    vec3 tex = texture(u_source, v_texCoord - float(i) * dx).xyz +
               texture(u_source, v_texCoord + float(i) * dx).xyz;

    signal += tex * coeffs[i - 1];
    sum += coeffs[i - 1] * 2.0;
  }

  vec4 tex = texture(u_source, v_texCoord);
  signal += tex.xyz;
  sum++;

  signal /= sum;

  return vec4(signal, tex.w);
}