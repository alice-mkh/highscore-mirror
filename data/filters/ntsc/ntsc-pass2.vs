void hs_main() {
  v_texCoord = texCoord - vec2(0.5 / u_inputSize.x, 0.0); // Compensate for decimate-by-2.
}