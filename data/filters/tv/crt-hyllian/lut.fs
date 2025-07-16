uniform float InputGamma; // 2.4, goes from 1.0 to 3.0

// This shouldn't be necessary but it seems some undefined values can
// creep in and each GPU vendor handles that differently. This keeps
// all values within a safe range
vec3 mixfix(vec3 a, vec3 b, float c) {
  return (a.z < 1.0) ? mix(a, b, c) : a;
}

vec4 hs_main() {
  vec3 imgColor = texture(u_source, v_texCoord).rgb;

  float LUT_Size = u_textureCRTLutSize.y;

  float red   = ( imgColor.r * (LUT_Size - 1.0) + 0.4999 ) / (LUT_Size * LUT_Size);
  float green = ( imgColor.g * (LUT_Size - 1.0) + 0.4999 ) / LUT_Size;
  float blue1 = (floor( imgColor.b  * (LUT_Size - 1.0) ) / LUT_Size) + red;
  float blue2 = ( ceil( imgColor.b  * (LUT_Size - 1.0) ) / LUT_Size) + red;
  float mixer = clamp(max((imgColor.b - blue1) / (blue2 - blue1), 0.0), 0.0, 32.0);

  vec3 color1 = texture(u_textureCRTLut, vec2(blue1, green)).rgb;
  vec3 color2 = texture(u_textureCRTLut, vec2(blue2, green)).rgb;

  vec3 color = mixfix(color1, color2, mixer);

  return vec4(pow(color, vec3(InputGamma)), 1.0);
}