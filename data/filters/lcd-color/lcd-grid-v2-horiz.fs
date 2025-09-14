#include "intsmear.inc"

vec4 hs_main()
{
  // integral of (1 - x^2 - x^4 + x^6)^2
  float coeffs_x[7];
  coeffs_x[0] = 1.0;
  coeffs_x[1] = -2.0/3.0;
  coeffs_x[2] = -1.0/5.0;
  coeffs_x[3] = 4.0/7.0;
  coeffs_x[4] = -1.0/9.0;
  coeffs_x[5] = -2.0/11.0;
  coeffs_x[6] = 1.0/13.0;

  float texelSize = u_passOutputRefSize.z;
  float range = u_outputSize.z;

  float tli = floor(v_texCoord.x/texelSize-0.4999);

  float subpix = (v_texCoord.x/texelSize - 0.4999 - tli)*3.0;
  float rsubpix = range/texelSize * 3.0;

  if (v_texCoord.y < 0.5) {
    return vec4(intsmear(subpix+1.0, rsubpix, 1.5, coeffs_x),
                intsmear(subpix    , rsubpix, 1.5, coeffs_x),
                intsmear(subpix-1.0, rsubpix, 1.5, coeffs_x), 0.0);
  } else {
    return vec4(intsmear(subpix-2.0, rsubpix, 1.5, coeffs_x),
                intsmear(subpix-3.0, rsubpix, 1.5, coeffs_x),
                intsmear(subpix-4.0, rsubpix, 1.5, coeffs_x), 0.0);
  }
}