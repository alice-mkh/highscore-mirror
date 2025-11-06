/*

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

/* Modified to trim down features and support highscore features like overscan crop */

uniform float ScanlineWeight;       // 0.3, goes from 0.2 to 0.6

// Mask
uniform float MaskBrightnessDark;    // 0.3, goes from 0.0 to 1.0
uniform float MaskBrightnessBright;  // 0.75, goes from 0.0 to 1.0

// Geometry
uniform vec2 Warp;                   // vec2(0.02, 0.01), goes from 0.0 to 0.25

// Color
uniform float ScanMaskBrightnessDep; // 0.2, goes between 0.0 and 0.333

uniform float BlendStrength;

in vec2 letterboxingScale;
in float maskSize;
in float maskOpacity;

#define pi 3.1415926535897932384626433

vec3 from_srgb(vec3 col) {
  vec3 cutoff = step(vec3(0.04045), col);
  vec3 higher = pow((col + vec3(0.055)) / vec3(1.055), vec3(2.4));
  vec3 lower = col / vec3(12.92);

  return mix(lower, higher, cutoff);
}

vec3 to_srgb(vec3 col) {
  vec3 cutoff = step(vec3(0.0031308), col);
  vec3 higher = vec3(1.055) * pow(col, vec3(1.0 / 2.4)) - vec3(0.055);
  vec3 lower = col * vec3(12.92);

  return mix(lower, higher, cutoff);
}

vec3 Mask(vec2 pos, float CGWG) {
  vec3 mask = vec3(CGWG);

  float m = fract(pos.x*0.3333);

  if (m<0.3333)
    mask.rgb = vec3(mask.r, mask.g, 1.0);
  else if (m<0.6666)
    mask.g = 1.0;
  else
    mask.rgb = vec3(1.0, mask.g, mask.b);
  return mask;
}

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
  float wid = ScanlineWeight + 0.15 * dot(color, vec3(0.25-0.8*x));   //0.8 vignette strength
  float weights = distance / wid;
  return 0.4 * exp(-weights * weights ) / wid;
}

#define pwr vec3(1.0/((-1.0*ScanlineWeight+1.0)*(-0.8*CGWG+1.0))-1.2)
// Returns gamma corrected output, compensated for scanline+mask embedded gamma
vec3 inv_gamma(vec3 col, vec3 power) {
  vec3 cir  = 1.0 - col;
       cir  = from_srgb(cir);
       col  = mix(to_srgb(col),to_srgb(1.0-cir),power);
  return col;
}

vec2 warp(vec2 pos) {
  pos = pos*2.0-1.0;
  pos *= letterboxingScale;
  pos *= vec2(1.0+pos.y*pos.y*Warp.x, 1.0+pos.x*pos.x*Warp.y);
  pos /= letterboxingScale;
  pos = pos*0.5+0.5;

  return pos;
}

vec4 process_field(float multiplier, float offset, float scanlineOffset) {
  vec2 pos = warp(v_texCoord - vec2(0.0, scanlineOffset * u_originalSize.w));
  float bounds = 1.0;

  float scanline = u_originalSize.w * multiplier;
  bounds = max(0.0, min(1.0, min (pos.y, 1.0 - pos.y) / scanline + 0.5));

  pos.y = max(0.0, min(pos.y * multiplier + offset, 1.0));

  vec2 bpos = pos;
  vec2 ps = u_originalSize.zw;
  vec2 dx = vec2(ps.x,0.0);

  bool has_scanlines = u_originalSize.y < 300.0 || u_interlaced;

  if (has_scanlines) {
    // Quilez
    vec2 ogl2 = pos*u_originalSize.xy;
    vec2 i = floor(pos*u_originalSize.xy) + 0.5;
    float f = ogl2.y - i.y;
    pos.y = (i.y + 4.0*f*f*f)*ps.y; // smooth
  }

  vec3 res = texture(u_source,pos).rgb;

  // Vignette
  float x = v_texCoord.x-0.5;
  x = x*x;

  float l = dot(vec3(ScanMaskBrightnessDep),res);

  // Color Spaces
  res = from_srgb(res);
  res = mix(vec3(0.0), res, vec3(bounds));

  float s = fract(bpos.y*u_originalSize.y-0.5);

  if (has_scanlines) {
    // Calculate CRT-Geom scanlines weight and apply
    float weight  = scanlineWeights(s, res, x);
    float weight2 = scanlineWeights(1.0-s, res, x);
    res *= weight + weight2;
  } else {
    // Darken the image a bit, so that it's consistent with interlaced video
    res *= 2.0 / 3.0;
  }

  return vec4(res, l);
}

vec4 hs_main() {
  vec3 res;
  float l;
  if (u_interlaced) {
    vec4 odd  = process_field(0.5, 0.0, 1.5);
    vec4 even = process_field(0.5, 0.5, 0.5);
    vec4 mixed;

    if (u_dominantField == FIELD_ODD)
      mixed = mix(odd, even, BlendStrength * 0.5);
    else
      mixed = mix(even, odd, BlendStrength * 0.5);

    res = mixed.rgb;
    l = mixed.w;
  } else {
    vec4 field = process_field(1.0, 0.0, 0.0);

    res = field.rgb;
    l = field.w;
  }

  vec3 orig = res;

  // Masks
  vec2 xy = v_texCoord*u_outputSize.xy/maskSize;
  float CGWG = mix(MaskBrightnessDark, MaskBrightnessBright, l);
  res *= Mask(xy, CGWG);

  res = mix(orig * 2.0 / 3.0, res, maskOpacity);
  res = inv_gamma(res,pwr);

  return vec4(res,1.0);
}