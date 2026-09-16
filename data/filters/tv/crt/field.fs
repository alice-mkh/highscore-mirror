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

#include "defs.inc"

in vec2 letterboxingScale;
in float scanlineOpacity;
in vec2 fieldOffset;

float scanlineWeights(float distance, vec3 color, float x) {
  // "wid" controls the width of the scanline beam, for each RGB
  // channel The "weights" lines basically specify the formula
  // that gives you the profile of the beam, i.e. the intensity as
  // a function of distance from the vertical center of the
  // scanline. In this case, it is gaussian if width=2, and
  // becomes nongaussian for larger widths. Ideally this should
  // be normalized so that the integral across the beam is
  // independent of its width. That is, for a narrower beam
  // "weights" should have a higher peak at the center of the
  // scanline than for a wider beam.
  float wid = SCANLINE_WEIGHT + 0.35 * dot(color, vec3(0.25-0.8*x));   //0.8 vignette strength
  float weights = distance / wid;
  return 0.4 * exp(-weights * weights ) / wid;
}

vec2 warp(vec2 pos) {
  pos = pos*2.0-1.0;
  pos *= letterboxingScale;
  pos *= vec2(1.0+pos.y*pos.y*WARP.x, 1.0+pos.x*pos.x*WARP.y);
  pos /= letterboxingScale;
  pos = pos*0.5+0.5;

  return pos;
}

vec4 hs_main() {
  vec2 pos = warp(v_texCoord + fieldOffset);

  vec2 bpos = pos;
  float ps = u_passOutputRefSize.w;

  // Quilez
  float ogl2 = pos.y*u_passOutputRefSize.y;
  float i = floor(pos.y*u_passOutputRefSize.y) + 0.5;
  float f = ogl2 - i;
  float y = (i + 4.0*f*f*f)*ps; // smooth

  pos.y = mix(pos.y, y, scanlineOpacity);

  // Vignette
  float x = v_texCoord.x-0.5;
  x = x*x;

  vec3 res = texture(u_passOutputRef, pos).rgb;

  // Assume all phosphors have the same relative brightness
  float l = dot(vec3(1.0 / 3.0), res);

  // Color Spaces
  res *= res;

  float s = fract(bpos.y*u_passOutputRefSize.y-0.5);

  vec3 orig = res;

  // Calculate CRT-Geom scanlines weight and apply
  float weight  = scanlineWeights(s, res, x);
  float weight2 = scanlineWeights(1.0-s, res, x);
  res *= weight + weight2;

  // Darken the image a bit, so that it's consistent with interlaced video
  orig *= 2.0 / 3.0;

  res = mix(orig, res, scanlineOpacity);

  return vec4(res, l);
}