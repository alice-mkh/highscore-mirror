#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

uniform vec3 u_leftColor;
uniform vec3 u_rightColor;

vec4 hs_main(vec2 uv) {
  mat4 colorMatrix = mat4(
    u_leftColor,   0.0,
    0.0, 0.0, 0.0, 0.0,
    u_rightColor,  0.0,
    0.0, 0.0, 0.0, 1.0
  );

  return colorMatrix * hs_texture(u_source, uv);
}

#endif