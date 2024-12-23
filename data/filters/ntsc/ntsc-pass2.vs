// NTSC-Adaptive
// based on Themaister's NTSC shader

uniform float Scale; // 1.0, goes from 0.2 to 2.5

out float auto_res;

void hs_main() {
  if (u_originalSize.x < 200.0)
    auto_res = 2.0;
  else if (u_originalSize.x > 450.0)
    auto_res = 0.5;
  else
    auto_res = 1.0;

  float res = Scale * auto_res;
  float originalSize = u_originalSize.x * auto_res;

  v_texCoord = texCoord - vec2(0.25 * (u_originalSize.z/auto_res)/4.0, 0.0); // Compensate for decimate-by-2.
}