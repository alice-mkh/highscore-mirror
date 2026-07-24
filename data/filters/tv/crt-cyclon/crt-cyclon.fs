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

uniform float Convergence;

uniform bool BlendFields;
uniform float BlendStrength;

in vec2 letterboxingScale;
in float maskOpacity;
in float scanlineOpacity;

#define pi 3.1415926535897932384626433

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
  float wid = ScanlineWeight + 0.35 * dot(color, vec3(0.25-0.8*x));   //0.8 vignette strength
  float weights = distance / wid;
  return 0.4 * exp(-weights * weights ) / wid;
}

#define pwr vec3(1.0/((-1.0*ScanlineWeight+1.0)*(-0.8*CGWG+1.0))-1.2)
// Returns gamma corrected output, compensated for scanline+mask embedded gamma
vec3 inv_gamma(vec3 col, vec3 power) {
  vec3 cir  = 1.0 - col;
       cir  *= cir;
       col  = mix(sqrt(col),sqrt(1.0-cir),power);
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

vec4 getField(sampler2D tex, vec4 size, vec2 uv, float multiplier, float offset) {
  vec2 pos = warp(uv);
  float bounds = 1.0;

  if (multiplier < 1.0) {
    float scanline = u_originalSize.w * multiplier;
    bounds = max(0.0, min(1.0, min(pos.y, 1.0 - pos.y) / scanline + 0.5));

    pos.y = max(0.0, min(pos.y * multiplier + offset, 1.0));
  }

  vec2 bpos = pos;
  vec2 ps = u_originalSize.zw;

  // Quilez
  vec2 ogl2 = pos*u_originalSize.xy;
  vec2 i = floor(pos*u_originalSize.xy) + 0.5;
  float f = ogl2.y - i.y;
  float y = (i.y + 4.0*f*f*f)*ps.y; // smooth

  pos.y = mix(pos.y, y, scanlineOpacity);

  // Vignette
  float x = uv.x-0.5;
  x = x*x;

  vec3 res;

  if (abs(Convergence) > 0.01) {
    vec2 dx = vec2(size.z * (1.0 + x * 4.0) * Convergence, 0.0);
    res = vec3(
      texture(tex, pos - dx).r,
      texture(tex, pos).g,
      texture(tex, pos + dx).b
    );
  } else {
    res = texture(tex, pos).rgb;
  }

  // Assume all phosphors have the same relative brightness
  float l = dot(vec3(1.0 / 3.0), res);

  // Color Spaces
  res *= res;

  if (multiplier < 1.0)
    res = mix(vec3(0.0), res, vec3(bounds));

  float s = fract(bpos.y*u_originalSize.y-0.5);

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

vec4 hs_main() {
  vec3 res;
  float l;
  if (u_interlaced) {
    if (BlendFields) {
      vec2 dy = vec2(0.0, u_originalSize.w);
      vec4 odd  = getField(u_source, u_sourceSize, v_texCoord - dy * 1.5, 0.5, 0.0);
      vec4 even = getField(u_source, u_sourceSize, v_texCoord - dy * 0.5, 0.5, 0.5);
      vec4 mixed;

      if (u_dominantField == FIELD_ODD)
        mixed = mix(odd, even, BlendStrength * 0.5);
      else
        mixed = mix(even, odd, BlendStrength * 0.5);

      res = mixed.rgb;
      l = mixed.w;
    } else {
      vec2 dy = vec2(0.0, u_originalSize.w);
      vec4 field;

      if (u_dominantField == FIELD_ODD)
        field = getField(u_source, u_sourceSize, v_texCoord - dy * 1.5, 0.5, 0.0);
      else
        field = getField(u_source, u_sourceSize, v_texCoord - dy * 0.5, 0.5, 0.5);

      res = field.rgb;
      l = field.w;
    }
  } else if (u_blendFrames) {
    vec4 frame1 = getField(u_source0, u_source0Size, v_texCoord, 1.0, 0.0);
    vec4 frame2 = getField(u_source1, u_source1Size, v_texCoord, 1.0, 0.0);
    vec4 mixed = mix(frame1, frame2, 0.5);

    res = mixed.rgb;
    l = mixed.w;
  } else {
    vec4 field = getField(u_source, u_sourceSize, v_texCoord, 1.0, 0.0);

    res = field.rgb;
    l = field.w;
  }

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