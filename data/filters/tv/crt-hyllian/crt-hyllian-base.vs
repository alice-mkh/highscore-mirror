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

// Presets greater than 0 disable the next 4 settings
uniform int MaskPreset; // 0 - custom; 1-2 - aperture; 3-4 - slot; 5 - dot

// Scanline settings
uniform float MinBeamWidth; // 0.72
uniform float MaxBeamWidth; // 1.0
uniform float ScanlinesStrength; // 0.72
uniform int ScanlinesShape; // 0 - sharp; 1 - soft

uniform bool VerticalScanlines;

out vec2 dx;
out vec2 dy;
out vec4 profile;

vec4 get_beam_profile() {
  float strength = (-0.16*float(ScanlinesShape)+ScanlinesStrength);
  vec4 bp = vec4(strength, MinBeamWidth, MaxBeamWidth, float(ScanlinesShape));

  if (MaskPreset == 1)  bp = vec4(0.72, 0.72, 1.00, 1.0);
  if (MaskPreset == 2)  bp = vec4(0.58, 0.72, 1.00, 1.0);
  if (MaskPreset == 3)  bp = vec4(0.58, 0.86, 1.00, 0.0);
  if (MaskPreset == 4)  bp = vec4(0.58, 0.86, 1.00, 1.0);
  if (MaskPreset == 5)  bp = vec4(0.58, 0.72, 1.00, 1.0);

  return bp;
}

void hs_main() {
  v_texCoord *= 1.0001;

  if (VerticalScanlines) {
    dx = vec2(0.0, u_sourceSize.w);
    dy = vec2(u_sourceSize.z, 0.0);
  } else {
    dx = vec2(u_sourceSize.z, 0.0);
    dy = vec2(0.0, u_sourceSize.w);
  }

  profile = get_beam_profile();
}