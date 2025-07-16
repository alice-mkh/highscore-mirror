uniform float OutputGamma; // 2.2, goes from 1.0 to 3.0
uniform float BrightBoost; // 1.0, goes from 0.5 to 2.0

uniform bool EnableGlow;
uniform float GlowRadius; // 4.0, goes from 2.0 to 4.0
uniform float GlowStrength; // 0.05

uniform bool VerticalScanlines;

uniform float MaskStrength; // 1.0
uniform float MaskGamma; // 2.4, goes from 1.0 to 3.0
uniform bool MonitorBGR;

uniform bool Curvature;
uniform bool CurvatureCylinder;
uniform float CurvatureRadius; // 5.0, goes from 1.5 to 10.0
uniform float CornerSize; // 0.04, goes from 0.01 to 1.0
uniform float CornerSmoothness; // 0.5, goes from 0.1 to 1.0

#define GAMMA_OUT(color) pow(color, vec3(1.0 / OutputGamma))

in vec2 mask_profile;

#define mask_phosphor_layout int(mask_profile.x)
#define mask_strength   mask_profile.y

// Shadow mask.
vec3 Mask(vec2 pos, int shadowMask) {
  const float maskDark  = 0.0;
  const float maskLight = 1.0;

  vec3 mask = vec3(maskDark);

  // Very compressed TV style shadow mask.
  if (shadowMask == 15) {
    float line = maskLight;
    float odd = 0.0;

    if (fract(pos.x*0.166666666) < 0.5) odd = 1.0;
    if (fract((pos.y + odd) * 0.5) < 0.5) line = maskDark;

    pos.x = fract(pos.x*0.333333333);

    if      (pos.x < 0.333) mask.b = maskLight;
    else if (pos.x < 0.666) mask.g = maskLight;
    else                    mask.r = maskLight;
    mask*=line;
  }

/*
  // Aperture-grille. This mask is the same as mask 2.
  else if (shadowMask == 16) {
    pos.x = fract(pos.x*0.333333333);

    if      (pos.x < 0.333) mask.b = maskLight;
    else if (pos.x < 0.666) mask.g = maskLight;
    else                    mask.r = maskLight;
  }
*/

  // Stretched VGA style shadow mask (same as prior shaders).
  else if (shadowMask == 16) {
    pos.x += pos.y*3.0;
    pos.x  = fract(pos.x*0.166666666);

    if      (pos.x < 0.333) mask.b = maskLight;
    else if (pos.x < 0.666) mask.g = maskLight;
    else                    mask.r = maskLight;
  }

  // VGA style shadow mask.
  else if (shadowMask == 17) {
    pos.xy  = floor(pos.xy*vec2(1.0, 0.5));
    pos.x  += pos.y*3.0;
    pos.x   = fract(pos.x*0.166666666);

    if      (pos.x < 0.333) mask.b = maskLight;
    else if (pos.x < 0.666) mask.g = maskLight;
    else                    mask.r = maskLight;
  }

  return mask;
}

/* Mask code pasted from subpixel_masks.h. Masks 3 and 4 added. */
vec3 mask_weights(vec2 coord, int phosphor_layout) {
//  if (lottes_mask > 0.5)
//    return Mask(coord);

  if (phosphor_layout > 14)
    return Mask(coord, phosphor_layout);

  vec3 weights = vec3(1.,1.,1.);

  const float on  = 1.;
  const float off = 0.;

  const vec3 red     = vec3(off, off, on );
  const vec3 green   = vec3(off, on,  off);
  const vec3 blue    = vec3(on,  off, off);
  const vec3 magenta = vec3(on,  off, on );
  const vec3 yellow  = vec3(off, on,  on );
  const vec3 cyan    = vec3(on,  on,  off);
  const vec3 black   = vec3(off, off, off);
  const vec3 white   = vec3(on,  on,  on );

  int w, z = 0;

  // This pattern is used by a few layouts, so we'll define it here
  vec3 aperture_classic = mix(magenta, green, floor(mod(coord.x, 2.0)));

  if (phosphor_layout == 0)
     return weights;

  else if (phosphor_layout == 1) {
    // classic aperture for RGB panels; good for 1080p, too small for 4K+
    // aka aperture_1_2_bgr
    weights  = aperture_classic;
    return weights;
  }

  else if (phosphor_layout == 2) {
    // Classic RGB layout; good for 1080p and lower
    vec3 aperture1[3];
    aperture1[0] = red; aperture1[1] = green; aperture1[2] = blue;

    z = int(floor(mod(coord.x, 3.0)));

    weights = aperture1[z];
    return weights;
  }

  else if (phosphor_layout == 3) {
    // black and white aperture; good for weird subpixel layouts and low brightness; good for 1080p and lower
    vec3 aperture2[3];
    aperture2[0] = black; aperture2[1] = white; aperture2[2] = black;

    z = int(floor(mod(coord.x, 3.0)));

    weights = aperture2[z];
    return weights;
  }

  else if (phosphor_layout == 4) {
    // reduced TVL aperture for RGB panels. Good for 4k.
    // aperture_2_4_rgb

    vec3 aperture3[4];
    aperture3[0] = red; aperture3[1] = yellow; aperture3[2] = cyan; aperture3[3] = blue;

    w = int(floor(mod(coord.x, 4.0)));

    weights = aperture3[w];
    return weights;
  }

  else if (phosphor_layout == 5) {
    // black and white aperture; good for weird subpixel layouts and low brightness; good for 4k
    vec3 aperture4[4];
    aperture4[0] = black; aperture4[1] = black; aperture4[2] = white; aperture4[3] = white;

    z = int(floor(mod(coord.x, 4.0)));

    weights = aperture4[z];
    return weights;
  }

  else if (phosphor_layout == 6) {
    // aperture_1_4_rgb; good for simulating lower
    vec3 aperture5[4];
    aperture5[0] = red; aperture5[1] = green; aperture5[2] = blue; aperture5[3] = black;

    z = int(floor(mod(coord.x, 4.0)));

    weights = aperture5[z];
    return weights;
  }

  else if (phosphor_layout == 7) {
    // 2x2 shadow mask for RGB panels; good for 1080p, too small for 4K+
    // aka delta_1_2x1_bgr
    vec3 inverse_aperture = mix(green, magenta, floor(mod(coord.x, 2.0)));
    weights               = mix(aperture_classic, inverse_aperture, floor(mod(coord.y, 2.0)));
    return weights;
  }

  else if (phosphor_layout == 8) {
    // delta_2_4x1_rgb
    vec3 delta1[8];
    delta1[0]     = red;  delta1[1]     = yellow; delta1[2]     = cyan; delta1[3]     = blue;
    delta1[4 + 0] = cyan; delta1[1 + 4] = blue;   delta1[2 + 4] = red;  delta1[3 + 4] = yellow;

    w = int(floor(mod(coord.y, 2.0)));
    z = int(floor(mod(coord.x, 4.0)));

    weights = delta1[w * 4 + z];
    return weights;
  }

  else if (phosphor_layout == 9) {
    // delta_1_4x1_rgb; dunno why this is called 4x1 when it's obviously 4x2 /shrug
    vec3 delta1[8];
    delta1[0]     = red;  delta1[1]     = green; delta1[2]     = blue; delta1[3]     = black;
    delta1[0 + 4] = blue; delta1[1 + 4] = black; delta1[2 + 4] = red;  delta1[3 + 4] = green;

    w = int(floor(mod(coord.y, 2.0)));
    z = int(floor(mod(coord.x, 4.0)));

    weights = delta1[w * 4 + z];
    return weights;
  }

  else if(phosphor_layout == 10) {
    // delta_2_4x2_rgb
    vec3 delta[16];
    delta[0]      = red;  delta[1]      = yellow; delta[2]      = cyan; delta[3]      = blue;
    delta[0 + 4]  = red;  delta[1 + 4]  = yellow; delta[2 + 4]  = cyan; delta[3 + 4]  = blue;
    delta[0 + 8]  = cyan; delta[1 + 8]  = blue;   delta[2 + 8]  = red;  delta[3 + 8]  = yellow;
    delta[0 + 12] = cyan; delta[1 + 12] = blue;   delta[2 + 12] = red;  delta[3 + 12] = yellow;

    w = int(floor(mod(coord.y, 4.0)));
    z = int(floor(mod(coord.x, 4.0)));

    weights = delta[w * 4 + z];
    return weights;
  }

  else if (phosphor_layout == 11) {
    // slot mask for RGB panels; looks okay at 1080p, looks better at 4K
    vec3 slotmask[24];
    slotmask[0]      = red;   slotmask[1]      = green; slotmask[2]      = blue;  slotmask[3]      = red;   slotmask[4]      = green; slotmask[5]      = blue;
    slotmask[0 + 6]  = red;   slotmask[1 + 6]  = green; slotmask[2 + 6]  = blue;  slotmask[3 + 6]  = black; slotmask[4 + 6]  = black; slotmask[5 + 6]  = black;
    slotmask[0 + 12] = red;   slotmask[1 + 12] = green; slotmask[2 + 12] = blue;  slotmask[3 + 12] = red;   slotmask[4 + 12] = green; slotmask[5 + 12] = blue;
    slotmask[0 + 18] = black; slotmask[1 + 18] = black; slotmask[2 + 18] = black; slotmask[3 + 18] = red;   slotmask[4 + 18] = green; slotmask[5 + 18] = blue;

    w = int(floor(mod(coord.y, 4.0)));
    z = int(floor(mod(coord.x, 6.0)));

    // use the indexes to find which color to apply to the current pixel
    weights = slotmask[w * 6 + z];
    return weights;
  }

  else if (phosphor_layout == 12) {
    // slot mask for RGB panels; looks okay at 1080p, looks better at 4K
    vec3 slotmask[24];
    slotmask[0]      = black; slotmask[1]      = white; slotmask[2]      = black; slotmask[3]      = black; slotmask[4]      = white; slotmask[5]      = black;
    slotmask[0 + 6]  = black; slotmask[1 + 6]  = white; slotmask[2 + 6]  = black; slotmask[3 + 6]  = black; slotmask[4 + 6]  = black; slotmask[5 + 6]  = black;
    slotmask[0 + 12] = black; slotmask[1 + 12] = white; slotmask[2 + 12] = black; slotmask[3 + 12] = black; slotmask[4 + 12] = white; slotmask[5 + 12] = black;
    slotmask[0 + 18] = black; slotmask[1 + 18] = black; slotmask[2 + 18] = black; slotmask[3 + 18] = black; slotmask[4 + 18] = white; slotmask[5 + 18] = black;

    w = int(floor(mod(coord.y, 4.0)));
    z = int(floor(mod(coord.x, 6.0)));

    // use the indexes to find which color to apply to the current pixel
    weights = slotmask[w * 6 + z];
    return weights;
  }

  else if (phosphor_layout == 13) {
    // based on MajorPainInTheCactus' HDR slot mask
    vec3 slot[32];
    slot[0]      = red;   slot[1]      = green; slot[2]      = blue;  slot[3]      = black; slot[4]      = red;   slot[5]      = green; slot[6]      = blue;  slot[7]      = black;
    slot[0 + 8]  = red;   slot[1 + 8]  = green; slot[2 + 8]  = blue;  slot[3 + 8]  = black; slot[4 + 8]  = black; slot[5 + 8]  = black; slot[6 + 8]  = black; slot[7 + 8]  = black;
    slot[0 + 16] = red;   slot[1 + 16] = green; slot[2 + 16] = blue;  slot[3 + 16] = black; slot[4 + 16] = red;   slot[5 + 16] = green; slot[6 + 16] = blue;  slot[7 + 16] = black;
    slot[0 + 24] = black; slot[1 + 24] = black; slot[2 + 24] = black; slot[3 + 24] = black; slot[4 + 24] = red;   slot[5 + 24] = green; slot[6 + 24] = blue;  slot[7 + 24] = black;

    w = int(floor(mod(coord.y, 4.0)));
    z = int(floor(mod(coord.x, 8.0)));

    weights = slot[w * 8 + z];
    return weights;
  }

  else if (phosphor_layout == 14) {
    // same as above but for RGB panels
    vec3 slot2[40];
    slot2[0]      = red;   slot2[1]      = yellow; slot2[2]      = green; slot2[3]      = blue;  slot2[4]      = blue;  slot2[5]      = red;   slot2[6]      = yellow; slot2[7]      = green; slot2[8 ]     = blue;  slot2[9]      = blue;
    slot2[0 + 10] = black; slot2[1 + 10] = green;  slot2[2 + 10] = green; slot2[3 + 10] = blue;  slot2[4 + 10] = blue;  slot2[5 + 10] = red;   slot2[6 + 10] = red;    slot2[7 + 10] = black; slot2[8 + 10] = black; slot2[9 + 10] = black;
    slot2[0 + 20] = red;   slot2[1 + 20] = yellow; slot2[2 + 20] = green; slot2[3 + 20] = blue;  slot2[4 + 20] = blue;  slot2[5 + 20] = red;   slot2[6 + 20] = yellow; slot2[7 + 20] = green; slot2[8 + 20] = blue;  slot2[9 + 20] = blue;
    slot2[0 + 30] = red;   slot2[1 + 30] = red;    slot2[2 + 30] = black; slot2[3 + 30] = black; slot2[4 + 30] = black; slot2[5 + 30] = black; slot2[6 + 30] = green;  slot2[7 + 30] = green; slot2[8 + 30] = blue;  slot2[9 + 30] = blue;

    w = int(floor(mod(coord.y, 4.0)));
    z = int(floor(mod(coord.x, 10.0)));

    weights = slot2[w * 10 + z];
    return weights;
  }

  else
    return weights;
}

vec3 get_bloom(sampler2D src, vec2 tex, vec2 dxy) {
  vec3 bloom = vec3(0.0);

  bloom += 0.001234403 * texture(src, tex - 4.0 * dxy).rgb;
  bloom += 0.014304688 * texture(src, tex - 3.0 * dxy).rgb;
  bloom += 0.082317798 * texture(src, tex - 2.0 * dxy).rgb;
  bloom += 0.235235546 * texture(src, tex -       dxy).rgb;
  bloom += 0.33381513  * texture(src, tex            ).rgb;
  bloom += 0.235235546 * texture(src, tex +       dxy).rgb;
  bloom += 0.082317798 * texture(src, tex + 2.0 * dxy).rgb;
  bloom += 0.014304688 * texture(src, tex + 3.0 * dxy).rgb;
  bloom += 0.001234403 * texture(src, tex + 4.0 * dxy).rgb;

  return bloom;
}

float h_corner(vec2 uv) {
  vec2  aspect       = vec2(1.0, u_outputSize.y/u_outputSize.x);
  float cornersize   = CornerSize * min(aspect.x, aspect.y);
  float cornersmooth = CornerSmoothness/100.0;

  vec2  d          = abs((2.0*uv - 1.0) * aspect) - (aspect - vec2(cornersize));
  float borderline = length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0) - cornersize;

  return smoothstep(cornersmooth, -cornersmooth, borderline);
}

vec2 h_warp(vec2 uv) {
  float r2 = CurvatureRadius * CurvatureRadius;
  vec2 max_size = vec2(sqrt((r2 - 2.0) / (r2 - 1.0)), 1.0);

  uv = 2.0 * uv - 1.0;

  if (CurvatureCylinder)
    uv *= sqrt((r2 - uv.x*uv.x) / (r2 - 2.0*uv.x*uv.x)) * max_size;
  else
    uv *= vec2(sqrt((r2 - 1.0) / (r2 - dot(uv, uv))));

  return uv * 0.5 + 0.5;
}

vec4 hs_main() {
  vec2    uv = Curvature ? h_warp(v_texCoord) : v_texCoord;
  float cval = Curvature ? h_corner(uv)       : 1.0;

  // Bloom: Vertical blur
  vec2 dy    = vec2(0.0, GlowRadius * u_sourceSize.w);

  vec3 bloom = EnableGlow ? get_bloom(u_source, uv, dy) : vec3(0.0);

  // Mask
  vec2 mask_coords = v_texCoord.xy * u_outputSize.xy;

  if (VerticalScanlines)
    mask_coords = mask_coords.yx;

  vec3 mask = mask_weights(mask_coords, mask_phosphor_layout);
  mask = MonitorBGR ? mask.bgr : mask;

  // CRT + Bloom + Mask + Curvature
  vec3 crt = BrightBoost * texture(u_passOutputCRT, uv).rgb;

  crt += GlowStrength * bloom;
  crt = clamp(crt, 0.0, 1.0);

  crt = GAMMA_OUT(crt);
  crt = mask + (1.0 - 2.0*mask)*pow(abs(mask - crt), mask*mask_strength*(MaskGamma - 1.0) + 1.0);
  crt *= cval;

  return vec4(crt, 1.0);
}