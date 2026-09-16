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

in vec2 pos;

vec4 hs_main() {
  if (u_scaleFactor > 1.5) {
    // RGB stripes

    float x = floor(mod(pos.x, 3.0));

    if (x < 0.5)
      return vec4(1.0, -1.0, -1.0, 1.0);
    else if (x < 1.5)
      return vec4(-1.0, 1.0, -1.0, 1.0);
    else
      return vec4(-1.0, -1.0, 1.0, 1.0);
  } else {
    // Green/magenta stripes

    float x = floor(mod(pos.x, 2.0));

    if (x < 0.5)
      return vec4(1.0, -1.0, 1.0, 1.0);
    else
      return vec4(-1.0, 1.0, -1.0, 1.0);
  }
}