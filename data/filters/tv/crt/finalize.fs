/*
Based on DariusG's crt-Cyclon
See https://github.com/libretro/slang-shaders/blob/master/crt/shaders/crt-Cyclon.slang

Heavily modified to:
- Split into 2 passes
- Support interlacing
- Have more consistent warping across different aspect ratios
- Scale with sizing
- Added the color matrix from zfast_crt_geo

---

DariusG presents

'crt-Cyclon'

Why? Because it's speedy!

A super-fast shader based on the magnificent crt-Geom, optimized for full speed
on a Xiaomi Note 3 Pro cellphone (around 170(?) gflops gpu or so)

This shader uses parts from:
crt-Geom (scanlines)
Quillez (main filter)
Grade (some primaries)
Dogway's inverse Gamma
Masks-slot-color handling, tricks etc are mine.

This program is free software; you can redistribute it and/or modify it
under the terms of the GNU General Public License as published by the Free
Software Foundation; either version 2 of the License, or (at your option)
any later version.

*/

uniform float ScanlineWeight;       // 0.3, goes from 0.2 to 0.6

uniform float MaskBrightnessDark;    // 0.3, goes from 0.0 to 1.0
uniform float MaskBrightnessBright;  // 0.75, goes from 0.0 to 1.0

uniform float BlendStrength;

in float maskOpacity;

// Copied from zfast_crt_geo
// Copyright (C) 2023 Jose Linares (Dogway)
// License: GPL-2.0-or-later
// NTSC-J (D93) -> Rec709 D65 Joint Matrix (with D93 simulation)
// This is compensated for a linearization hack (RGB*RGB and then sqrt())
const mat3 P22D93 = mat3(
   1.00000, 0.00000, -0.06173,
   0.07111, 0.96887, -0.01136,
   0.00000, 0.08197,  1.07280
);

vec3 Mask(vec2 pos, float CGWG) {
  vec3 mask = vec3(CGWG);

  if (u_scaleFactor > 1.5) {
    float m = fract(pos.x*0.333333);

    if (m<0.333333)
      mask.r = 1.0;
    else if (m<0.6666667)
      mask.g = 1.0;
    else
      mask.b = 1.0;
  } else {
    float m = fract(pos.x*0.5);

    if (m<0.5)
      mask.rb = vec2(1.0);
    else
      mask.g = 1.0;
  }

  return mask;
}

#define pwr vec3(1.0/((-1.0*ScanlineWeight+1.0)*(-0.8*CGWG+1.0))-1.2)
// Returns gamma corrected output, compensated for scanline+mask embedded gamma
vec3 inv_gamma(vec3 col, vec3 power) {
  vec3 cir  = 1.0 - col;
       cir  *= cir;
       col  = mix(sqrt(col),sqrt(1.0-cir),power);
  return col;
}

vec4 hs_main() {
  vec4 image = texture(u_source0, v_texCoord);

  if (u_interlaced || u_blendFrames) {
    vec4 previous = texture(u_source1, v_texCoord);
    float strength = u_blendFrames ? 1.0 : BlendStrength;

    image = mix(image, previous, strength * 0.5);
  }

  vec3 res = image.rgb;
  float l = image.w;

  vec3 orig = res;

  // Masks
  vec2 xy = v_texCoord*u_outputSize.xy;
  float CGWG = mix(MaskBrightnessDark, MaskBrightnessBright, l);
  res *= Mask(xy, CGWG);

  res = mix(orig * 2.0 / 3.0, res, maskOpacity);
  res *= P22D93;
  res = clamp(res, 0.0, 1.0);
  res = inv_gamma(res,pwr);

  return vec4(res,1.0);
}