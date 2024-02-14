#ifdef VERTEX

void hs_main() {
}

#else // FRAGMENT

uniform bool u_recolor;
uniform vec3 u_sourcePalette[12];
uniform vec3 u_targetPalette[12];

vec4 hs_main() {
  if (!u_recolor)
    return hs_texture(uv);

  vec3 rgb = hs_texture(uv).rgb;

  for (int i = 0; i < 12; i++) {
    if (rgb == u_sourcePalette[i])
      return vec4(u_targetPalette[i], 1);
  }

  return vec4(rgb, 1);
}

#endif