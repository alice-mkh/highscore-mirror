// NTSC-Adaptive
// based on Themaister's NTSC shader

uniform float Scale;       // 1.0, goes from 0.2 to 2.5
uniform int Phases;        // -1 - Auto, 2 - 320px, 3 - 256px, 4 - Mixed
uniform int MergeFields;   // -1 - Auto, 0 - No, 1 - Yes
uniform float Saturation;  // 1.0
uniform float Brightness;  // 1.0
uniform float Artifacting; // 0.0 for S-Video, 1.0 for composite, 2.0 for RF
uniform float Fringing;    // 0.0 for S-Video, 1.0 for composite, 2.0 for RF

#define PI 3.14159265

out mat3 mix_mat;
out float auto_res;
out vec2 pix_no;
out float effective_phase;
out float chroma_mod_freq;
out float merge_fields;

void hs_main() {
  if (u_originalSize.x < 200.0)
    auto_res = 2.0;
  else if (u_originalSize.x > 450.0)
    auto_res = 0.5;
  else
    auto_res = 1.0;

  float res = min(Scale * auto_res, 1.0);
  float originalSize = u_originalSize.x * auto_res;

  pix_no = v_texCoord * u_originalSize.xy * vec2(res, res/auto_res) * vec2(4.0,1.0);

  int phase;

  if (Phases == -1)
    phase = (originalSize > 300.0) ? 2 : 3;
  else if (Phases == 1)
    phase = 1;
  else if (Phases == 2)
    phase = 2;
  else if (Phases == 3)
    phase = 3;
  else
    phase = 4;

  effective_phase = float(phase);

  if (phase == 1)
    chroma_mod_freq = PI / 4.0 * auto_res;
  else if (phase == 2)
    chroma_mod_freq = 4.0 * PI / 15.0;
  else
    chroma_mod_freq = PI / 3.0;

  if (MergeFields == -1)
    merge_fields = (phase >= 3) ? 1.0 : 0.0;
  else if (MergeFields == 1)
    merge_fields = 1.0;
  else
    merge_fields = 0.0;

  mix_mat = mat3(
    Brightness, Fringing, Fringing,
    Artifacting, 2.0 * Saturation, 0.0,
    Artifacting, 0.0, 2.0 * Saturation
  );
}