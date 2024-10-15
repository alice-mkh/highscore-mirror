_OUT_ vec2 pix_no;

void hs_main() {
  pix_no = v_texCoord * u_outputSize.xy;
}