/*
Based on DariusG's crt-Cyclon
See https://github.com/libretro/slang-shaders/blob/master/crt/shaders/crt-Cyclon.slang

Heavily modified to:
- Split into 2 passes
- Support interlacing
- Remove curvature and vignette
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

uniform int Mask;

in vec2 pos;

#define RED   (vec3(1.0, -1.0, -1.0))
#define GREEN (vec3(-1.0, 1.0, -1.0))
#define BLUE  (vec3(-1.0, -1.0, 1.0))

vec3 apertureGrilleRGB() {
  float x = floor(mod(pos.x, 3.0));

  if (x < 0.5)
    return RED;
  else if (x < 1.5)
    return GREEN;
  else
    return BLUE;
}

vec3 apertureGrilleCGWG() {
  // Green/magenta stripes
  float x = floor(mod(pos.x, 2.0));

  if (x < 0.5)
    return max(RED, BLUE);
  else
    return GREEN;
}

vec3 slotMask() {
  float x = floor(mod(pos.x, 3.0));
  float yOffset = floor(mod(pos.x, 6.0) / 3.0);
  float border = 1.0;
  float multiplier = 1.0;

  // Have 6px tall slots on hidpi, 4px otherwise (incl. 1px of spacing)
  if (u_scaleFactor > 1.5) {
    if (floor(mod(pos.y + yOffset * 3.0, 6.0)) < 0.5)
      multiplier = 0.5;

    multiplier *= 6.0 / (5.0 + 0.5);
  } else {
    if (floor(mod(pos.y + yOffset * 2.0, 4.0)) < 0.5)
      multiplier = 2.0 / 3.0;

    multiplier *= 4.0 / (3.0 + 2.0 / 3.0);
  }

  if (x < 0.5)
    return RED * multiplier;
  else if (x < 1.5)
    return GREEN * multiplier;
  else
    return BLUE * multiplier;
}

vec3 dotMask() {
  // Modified Lottes-like mask:
  // rRgGbB
  // GbBrRg

  float xOffset;
  float m1 = 0.5;
  float m2 = 1.0;

  if (u_scaleFactor > 1.5) {
    xOffset = floor(mod(pos.y, 4.0) / 2.0);

    m1 = m2 = 1.0;
  } else {
    xOffset = floor(mod(pos.y, 2.0));
  }

  float x = floor(mod(pos.x + xOffset * 3.0, 6.0));

  float m = 2.0 / (m1 + m2);

  if (x < 1.5)
    return RED * (x < 0.5 ? m1 : m2) * m;
  else if (x < 3.5)
    return GREEN * (x < 2.5 ? m1 : m2) * m;
  else
    return BLUE * (x < 4.5 ? m1 : m2) * m;
}

vec4 hs_main() {
  vec3 mask;

  if (Mask == MASK_DOT) {
    mask = dotMask();
  } else if (Mask == MASK_SLOT) {
    mask = slotMask();
  } else if (Mask == MASK_APERTURE) {
    if (u_scaleFactor > 1.5)
      mask = apertureGrilleRGB();
    else
      mask = apertureGrilleRGB();
  } else {
    mask = vec3(MASK_BRIGHTNESS_BRIGHT);
  }

  return vec4(mask, 1.0);
}