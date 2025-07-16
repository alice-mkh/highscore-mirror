/*
    Hyllian's CRT Shader

    Copyright (C) 2011-2024 Hyllian

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in
    all copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
    THE SOFTWARE.
*/

uniform bool VerticalScanlines;
uniform bool HighResScanlines;
uniform bool AntiRinging;
uniform float InterlacingBlendStrength;

in vec2 dx;
in vec2 dy;
in vec4 profile;

// Horizontal cubic filter.
// Some known filters use these values:

//    B = 0.5, C = 0.0        =>  A sharp almost gaussian filter.
//    B = 0.0, C = 0.0        =>  Hermite cubic filter.
//    B = 1.0, C = 0.0        =>  Cubic B-Spline filter.
//    B = 0.0, C = 0.5        =>  Catmull-Rom Spline filter.
//    B = C = 1.0/3.0         =>  Mitchell-Netravali cubic filter.
//    B = 0.3782, C = 0.3109  =>  Robidoux filter.
//    B = 0.2620, C = 0.3690  =>  Robidoux Sharp filter.

// For more info, see: http://www.imagemagick.org/Usage/img_diagrams/cubic_survey.gif

const vec2 offset = vec2(0.5);

// Change these params to configure the horizontal filter.
const float  B =  0.0;
const float  C =  0.5;

const mat4 invX = mat4( (          -B - 6.0*C)/6.0,          (3.0*B + 12.0*C)/6.0, (-3.0*B - 6.0*C)/6.0,             B/6.0,
                        (12.0 - 9.0*B - 6.0*C)/6.0, (-18.0 + 12.0*B +  6.0*C)/6.0,                  0.0, (6.0 - 2.0*B)/6.0,
                       -(12.0 - 9.0*B - 6.0*C)/6.0, ( 18.0 - 15.0*B - 12.0*C)/6.0, ( 3.0*B + 6.0*C)/6.0,             B/6.0,
                        (           B + 6.0*C)/6.0,                            -C,                  0.0,               0.0);


#define scanlines_strength profile.x
#define beam_min_width     profile.y
#define beam_max_width     profile.z
#define scanlines_shape    profile.w

vec3 get_scanlines(vec3 d0, vec3 d1, vec3 color0, vec3 color1, float scan_shape) {
  if (scan_shape > 0.5) {
    d0 = exp(-16.0*d0*d0);
    d1 = exp(-16.0*d1*d1);
  } else {
    d0 = vec3(1.0)-smoothstep(0.0, 0.5, d0);
    d1 = vec3(1.0)-smoothstep(0.0, 0.5, d1);
  }

  return (color0*d0+color1*d1);
}

vec3 get_field(float multiplier, float fieldOffset, float scanlineOffset) {
  vec2 pix_coord = v_texCoord;
  pix_coord.y = max(0.0, min(pix_coord.y * multiplier + fieldOffset, 1.0));
  pix_coord = pix_coord * u_sourceSize.xy - offset + vec2(0.0, scanlineOffset);

  vec2 lr_pxc = floor(pix_coord);
  vec2 hr_pxc = VerticalScanlines ? vec2(pix_coord.x, lr_pxc.y) : vec2(lr_pxc.x, pix_coord.y);

  vec2 tc = ( (HighResScanlines ? hr_pxc : lr_pxc) + offset ) * u_sourceSize.zw;

  vec2 fp = VerticalScanlines ? fract(pix_coord.yx) : fract(pix_coord);

  vec4 c00 = texture(u_source, tc     - dx);
  vec4 c01 = texture(u_source, tc         );
  vec4 c02 = texture(u_source, tc     + dx);
  vec4 c03 = texture(u_source, tc + 2.0*dx);

  vec4 c10, c11, c12, c13;

  if (!HighResScanlines) {
    c10 = texture(u_source, tc     - dx + dy);
    c11 = texture(u_source, tc          + dy);
    c12 = texture(u_source, tc     + dx + dy);
    c13 = texture(u_source, tc + 2.0*dx + dy);
  } else {
    c10 = c00;
    c11 = c01;
    c12 = c02;
    c13 = c03;
  }

  mat4 color_matrix0 = mat4(c00, c01, c02, c03);
  mat4 color_matrix1 = mat4(c10, c11, c12, c13);

  vec4 invX_Px    = vec4(fp.x*fp.x*fp.x, fp.x*fp.x, fp.x, 1.0) * invX;
  vec4 color0     = color_matrix0 * invX_Px;
  vec4 color1     = color_matrix1 * invX_Px;

  if (AntiRinging) {
    // Get min/max samples
    vec4 min_sample0 = min(c01,c02);
    vec4 max_sample0 = max(c01,c02);
    vec4 min_sample1 = min(c11,c12);
    vec4 max_sample1 = max(c11,c12);

    color0 = clamp(color0, min_sample0, max_sample0);
    color1 = clamp(color1, min_sample1, max_sample1);
  }

  float pos0 = fp.y;
  float pos1 = 1.0 - fp.y;

  vec3 lum0 = mix(vec3(beam_min_width), vec3(beam_max_width), color0.rgb);
  vec3 lum1 = mix(vec3(beam_min_width), vec3(beam_max_width), color1.rgb);

  vec3 d0 = scanlines_strength*pos0/(lum0*lum0+0.0000001);
  vec3 d1 = scanlines_strength*pos1/(lum1*lum1+0.0000001);

  return get_scanlines(d0, d1, color0.rgb, color1.rgb, scanlines_shape);
}

vec4 hs_main() {
  vec3 color;

  if (u_interlaced) {
    vec3 odd  = get_field(0.5, 0.0, -1.0);
    vec3 even = get_field(0.5, 0.5, -0.5);

    if (u_dominantField == FIELD_ODD)
      color = mix(odd, even, InterlacingBlendStrength * 0.5);
    else
      color = mix(even, odd, InterlacingBlendStrength * 0.5);
  } else {
    color = get_field(1.0, 0.0, 0.0);
  }

  return vec4(color, 1.0);
}