#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

uniform mat4 u_colorMatrix;

vec4 hs_main(vec2 uv) {
  return u_colorMatrix * texture(u_source, uv);
}

#endif