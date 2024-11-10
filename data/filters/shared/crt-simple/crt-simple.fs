/*
 *  CRT-simple shader
 *
 *  Copyright (C) 2011 DOLLS. Based on cgwg's CRT shader.
 *  ported and improved by DariusG @2023
 *  This program is free software; you can redistribute it and/or modify it
 *  under the terms of the GNU General Public License as published by the Free
 *  Software Foundation; either version 2 of the License, or (at your option)
 *  any later version.
 *
 *
 */

in float interlaceScale;

uniform float Distortion; // 0.12, goes from 0 to 0.3
uniform float ScanlineWeight; // 0.3, goes from 0.2 to 0.6
uniform float Downscale; // 1.0, goes from 1.0 to 2.0
uniform float InputGamma; // 2.4, goes from 0.0 to 4.0
uniform float OutputGamma; // 2.2, goes from 0.0 to 4.0
uniform float MaskBrightness; // 0.7, goes from 0.0 to 1.0
uniform float MaskSize; // 1.0, goes from 1.0 to 2.0
uniform bool Monochrome; // false

#define CURVATURE
#define outgamma 1.0 / OutputGamma

// Calculate the influence of a scanline on the current pixel.
//
// 'distance' is the distance in texture coordinates from the current
// pixel to the scanline in question.
// 'color' is the colour of the scanline at the horizontal location of
// the current pixel.
vec4 scanlineWeights(float distance, vec4 color) {
  // The "width" of the scanline beam is set as 2*(1 + x^4) for
  // each RGB channel.
  vec4 wid = 2.0 + 2.0 * pow(color, vec4(4.0));

  // The "weights" lines basically specify the formula that gives
  // you the profile of the beam, i.e. the intensity as
  // a function of distance from the vertical center of the
  // scanline. In this case, it is gaussian if width=2, and
  // becomes nongaussian for larger widths. Ideally this should
  // be normalized so that the integral across the beam is
  // independent of its width. That is, for a narrower beam
  // "weights" should have a higher peak at the center of the
  // scanline than for a wider beam.
  vec4 weights = vec4(distance / ScanlineWeight);
  return 1.4 * exp(-pow(weights * inversesqrt(0.5 * wid), wid)) / (0.6 + 0.2 * wid);
}

vec2 Distort(vec2 coord) {
  coord.y /= interlaceScale;

  vec2 CURVATURE_DISTORTION = vec2(Distortion, Distortion*1.5);
  // Barrel distortion shrinks the display area a bit, this will allow us to counteract that.
  vec2 barrelScale = 1.0 - (0.23 * CURVATURE_DISTORTION);
  coord -= vec2(0.5);
  float rsq = coord.x * coord.x + coord.y * coord.y;
  coord += coord * (CURVATURE_DISTORTION * rsq);
  coord *= barrelScale;
  if (abs(coord.x) >= 0.5 || abs(coord.y) >= 0.5)
    coord = vec2(-1.0); // If out of bounds, return an invalid value.
  else
    coord += vec2(0.5);

  coord.y *= interlaceScale;

  return coord;
}

vec4 hs_main() {
  vec2 xy;

#ifdef CURVATURE
  xy = Distort(v_texCoord); float xblur = xy.x;
#else
  xy = v_texCoord;
#endif
  // Of all the pixels that are mapped onto the texel we are
  // currently rendering, which pixel are we currently rendering?
  vec2 ratio_scale = xy * u_sourceSize.xy - 0.5;
  vec2 uv_ratio = fract(ratio_scale/Downscale);

  // Snap to the center of the underlying texel.
  xy = (floor(ratio_scale) + 0.5) / u_sourceSize.xy;
  xy.x = xblur;
  // Calculate the effective colour of the current and next
  // scanlines at the horizontal location of the current pixel.
  vec4 col  = texture(u_source, xy);
  col=pow(col,vec4(InputGamma));
  vec4 col2 = texture(u_source, xy + vec2(0.0, u_sourceSize.w));
  col2=pow(col2,vec4(InputGamma));

  // Calculate the influence of the current and next scanlines on
  // the current pixel.
  vec4 weights  = scanlineWeights(uv_ratio.y, col);
  vec4 weights2 = scanlineWeights(1.0 - uv_ratio.y, col2);

  vec3 mul_res  = (col * weights + col2 * weights2).rgb;
  vec2 fragCoord = v_texCoord*u_outputSize.xy;

  if (!Monochrome) {
    // dot-mask emulation:
    vec3 dotMaskWeights = mix(vec3(MaskBrightness), vec3(1.0),fract(fragCoord.x*0.5/MaskSize));

    mul_res *= dotMaskWeights;
  }

  return vec4(vec3(pow(mul_res, vec3(outgamma))), 1.0);
}