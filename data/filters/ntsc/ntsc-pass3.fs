// NTSC-Adaptive
// based on Themaister's NTSC shader

uniform float Sharpness;      // 0.0, goes from -10.0 to 10.0, negative - adaptive
uniform float SharpnessShape; // 0.75, goes from 0.5 to 1.0
uniform float Gamma;          // 1.0, goes from 0.25 to 2.5

in float auto_res;

const mat3 yiq2rgb_mat = mat3(
  1.0, 0.956, 0.6210,
  1.0, -0.2720, -0.6474,
  1.0, -1.1060, 1.7046
);

vec3 yiq2rgb(vec3 yiq) {
  return yiq * yiq2rgb_mat;
}

vec4 hs_main() {
  vec2 offsetx = vec2(0.5 * u_originalSize.z/auto_res, 0.0);
  vec2 dx = vec2(0.25 * u_originalSize.z/auto_res, 0.0)/4.0;
  vec2 texcoord = v_texCoord + dx;

  vec3 l1  = texture(u_source, texcoord +      offsetx).xyz;
  vec3 l2  = texture(u_source, texcoord -      offsetx).xyz;
  vec3 l3  = texture(u_source, texcoord + 0.50*offsetx).xyz;
  vec3 l4  = texture(u_source, texcoord - 0.50*offsetx).xyz;
  vec3 ref = texture(u_source, texcoord).xyz;

  float lum1 = min(texture(u_source, v_texCoord - dx).a, texture(u_source, v_texCoord + dx).a);
  float lum2 = max(ref.x, 0.0);

  float dif = max(max(abs(l1.x-l2.x), abs(l1.y-l2.y)), max(abs(l1.z-l2.z), abs(l1.x*l1.x-l2.x*l2.x)));
  float dff = max(max(abs(l3.x-l4.x), abs(l3.y-l4.y)), max(abs(l3.z-l4.z), abs(l3.x*l3.x-l4.x*l4.x)));

  float lc = (1.0-smoothstep(0.10, 0.20, abs(lum2-lum1)))*pow(dff, 0.125);

  float sweight = smoothstep(0.05-0.03*lc, 0.45 - 0.40*lc, dif);

  vec3 signal = ref;

  if (abs(Sharpness) > -0.1) {
    float lummix = mix(lum2, lum1, 0.1*abs(Sharpness));
    float lm1 =  mix(lum2*lum2, lum1*lum1, 0.1*abs(Sharpness)); lm1 = sqrt(lm1);
    float lm2 =  mix(sqrt(lum2), sqrt(lum1), 0.1*abs(Sharpness)); lm2 = lm2*lm2;

    float k1 = abs(lummix - lm1) + 0.00001;
    float k2 = abs(lummix - lm2) + 0.00001;

    lummix = min((k2*lm1 + k1*lm2)/(k1+k2), 1.0);

    signal.x = mix(lum2, lummix, smoothstep(0.25, 0.4, pow(dff, 0.125)));
    signal.x = min(signal.x, max(SharpnessShape*signal.x, lum2));
  } else {
    signal.x = clamp(signal.x, 0.0, 1.0);
  }

  vec3 rgb = signal;
  if (Sharpness < -0.1)
    rgb.x = mix(ref.x, rgb.x, sweight);

  rgb.x = pow(rgb.x, 1.0/Gamma);
  rgb = clamp(yiq2rgb(rgb), 0.0, 1.0);

  return vec4(rgb, 1.0);
}