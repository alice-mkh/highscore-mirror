#include "defs.inc"
#include "scale.inc"

out float chromaGain;

void hs_main() {
  chromaGain = getChromaGain();
}