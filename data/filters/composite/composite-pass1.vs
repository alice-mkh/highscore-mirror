// NTSC-Adaptive
// based on Themaister's NTSC shader

// Heavily modified to improve accuracy and add PAL support

out float auto_res;

void hs_main() {
  if (u_originalSize.x < 200.0)
    auto_res = 2.0;
  else if (u_originalSize.x > 450.0)
    auto_res = 0.5;
  else
    auto_res = 1.0;
}