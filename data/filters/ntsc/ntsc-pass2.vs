// NTSC-Adaptive
// based on Themaister's NTSC shader

uniform float Scale; // 1.0, goes from 0.2 to 2.5
uniform int Phases;  // -1 - Auto, 2 - 320px, 3 - 256px, 4 - Mixed

out float auto_res;
out float effective_phase;

void hs_main() {
  if (u_originalSize.x < 200.0)
    auto_res = 2.0;
  else if (u_originalSize.x > 450.0)
    auto_res = 0.5;
  else
    auto_res = 1.0;

  float res = Scale * auto_res;
  float originalSize = u_originalSize.x * auto_res;

  int phase;

  if (Phases == -1)
    phase = (originalSize > 300.0) ? 2 : 3;
  else
    phase = Phases;

  effective_phase = float(phase);

  v_texCoord = texCoord - vec2(0.25 * (u_originalSize.z/auto_res)/4.0, 0.0); // Compensate for decimate-by-2.
}