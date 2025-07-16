uniform int DisplayRes; // 0 - 1080p, 1 - 4K
uniform int MaskPreset; // 0 - custom; 1-2 - aperture; 3-4 - slot; 5 - dot
uniform int PhosphorLayout; // 0 - none; 1-6 aperture; 7-10 dot; 15-17 lottes
uniform float MaskStrength; // 1.0

out vec2 mask_profile;

vec2 get_beam_profile() {
  vec2 bp = vec2(float(PhosphorLayout), MaskStrength);

  if (DisplayRes == 0) {
    if (MaskPreset == 1)  bp = vec2( 1.0, 1.00);
    if (MaskPreset == 2)  bp = vec2( 2.0, 1.00);
    if (MaskPreset == 3)  bp = vec2(11.0, 1.00);
    if (MaskPreset == 4)  bp = vec2(11.0, 1.00);
    if (MaskPreset == 5)  bp = vec2( 7.0, 1.00);
  } else {
    if (MaskPreset == 1)  bp = vec2( 2.0, 1.00);
    if (MaskPreset == 2)  bp = vec2( 4.0, 1.00);
    if (MaskPreset == 3)  bp = vec2(14.0, 1.00);
    if (MaskPreset == 4)  bp = vec2(14.0, 1.00);
    if (MaskPreset == 5)  bp = vec2( 9.0, 1.00);
  }

  return bp;
}

void hs_main() {
  v_texCoord *= vec2(1.0001);

  mask_profile = get_beam_profile();
}