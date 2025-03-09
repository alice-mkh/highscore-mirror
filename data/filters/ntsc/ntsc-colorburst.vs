// NTSC-Adaptive
// based on Themaister's NTSC shader

out vec2 pix_no;
out float res;

void hs_main() {
  float auto_res;

  if (u_originalSize.x < 200.0)
    auto_res = 2.0;
  else if (u_originalSize.x > 450.0)
    auto_res = 0.5;
  else
    auto_res = 1.0;

  res = min(auto_res, 1.0);

  pix_no = v_texCoord * vec2(res, 1.0) * u_outputSize.xy;
}