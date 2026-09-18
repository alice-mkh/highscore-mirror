#include "intsmear.inc"

// integral of (1 - 2x^4 + x^6)^2
const float coeffs_y[7] = float[7](
  1.0, 0.0, -4.0/5.0, 2.0/7.0, 4.0/9.0, -4.0/11.0, 1.0/13.0
);

vec4 hs_main()
{
  float texelSize = u_passOutputRefSize.w;
  float range = u_outputSize.w;

  float tli = floor(v_texCoord.y/texelSize-0.4999);

  float subpix = v_texCoord.y/texelSize - 0.4999 - tli;
  float rsubpix = range/texelSize;
  float tcol = intsmear(subpix    ,rsubpix, 0.63, coeffs_y);
  float bcol = intsmear(subpix-1.0,rsubpix, 0.63, coeffs_y);

  return vec4(tcol, bcol, 0.0, 0.0);
}