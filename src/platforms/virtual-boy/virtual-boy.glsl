#ifdef VERTEX

void hs_main() {}

#else // FRAGMENT

uniform mat4 u_colorMatrix;

vec4 hs_main() {
  return u_colorMatrix * texture(u_texture, v_texCoord);
}

#endif