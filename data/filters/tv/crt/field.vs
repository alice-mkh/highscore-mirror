#include "defs.inc"

void hs_main() {
  if (u_interlaced) {
    if (u_field == FIELD_ODD)
      v_texCoord.y += u_passOutputRefSize.w * 0.25;
    else
      v_texCoord.y -= u_passOutputRefSize.w * 0.25;
  }

  v_texCoord *= 1.0001;
}