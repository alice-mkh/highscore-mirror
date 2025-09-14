#include "intsmear.inc"

vec4 hs_main()
{
  // integral of (1 - 2x^4 + x^6)^2
  float coeffs_y[7];
  coeffs_y[0] = 1.0;
  coeffs_y[1] = 0.0;
  coeffs_y[2] = -4.0/5.0;
  coeffs_y[3] = 2.0/7.0;
  coeffs_y[4] = 4.0/9.0;
  coeffs_y[5] = -4.0/11.0;
  coeffs_y[6] = 1.0/13.0;

  float texelSize = u_passOutputRefSize.w;
  float range = u_outputSize.w;

  float tli = floor(v_texCoord.y/texelSize-0.4999);

  float subpix = v_texCoord.y/texelSize - 0.4999 - tli;
  float rsubpix = range/texelSize;
  float tcol = intsmear(subpix    ,rsubpix, 0.63, coeffs_y);
  float bcol = intsmear(subpix-1.0,rsubpix, 0.63, coeffs_y);

  return vec4(tcol, bcol, 0.0, 0.0);
}