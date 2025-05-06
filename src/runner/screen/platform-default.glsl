#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

vec4 hs_main(vec2 uv) {
  return texture(u_source, uv);
}

#endif