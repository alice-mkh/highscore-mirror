#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

vec4 hs_main() {
  return texture(u_texture, v_texCoord);
}

#endif