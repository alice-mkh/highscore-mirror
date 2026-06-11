// Adapted from https://github.com/hizzlekizzle/quark-shaders/tree/master/AANN.shader
// Authors: nyanpasu64, wareya
// License: MIT

#define NOT(fl) (1.0 - fl)
#define YES(fl) fl

vec4 getLQV(vec3 mine) {
  return vec4(
    mine.r, mine.g, mine.b,
    mine.r * 0.2989 + mine.g * 0.5870 + mine.b * 0.1140
  );
}

vec4 getPoint(vec2 uv) {
  vec3 rgb = texture(u_source, uv).rgb;
  rgb *= rgb;

  return getLQV(rgb);
}

vec3 fromLQV(vec4 mine) {
  float f = mine.w / (mine.r * 0.2989 + mine.g * 0.5870 + mine.b * 0.1140);
  return vec3(mine.rgb) * f;
}

vec3 percent(float ssize, float tsize, float coord) {
  float minfull = (coord * tsize - 0.5) / tsize * ssize;
  float maxfull = (coord * tsize + 0.5) / tsize * ssize;

  float realfull = floor(maxfull);

  if (minfull > realfull)
    return vec3(1, (realfull + 0.5) / ssize, (realfull + 0.5) / ssize);

  return vec3(
    (maxfull - realfull) / (maxfull - minfull),
    (realfull - 0.5) / ssize,
    (realfull + 0.5) / ssize
  );
}

vec4 hs_main() {
  float gamma = 3.0;
  vec3 xstuff = percent(u_sourceSize.x, u_outputSize.x, v_texCoord.x);
  vec3 ystuff = percent(u_sourceSize.y, u_outputSize.y, v_texCoord.y);

  float xkeep = xstuff[0];
  float ykeep = ystuff[0];

  // get points to interpolate across, in linear rgb
  vec4 a = getPoint(vec2(xstuff[1], ystuff[1]));
  vec4 b = getPoint(vec2(xstuff[2], ystuff[1]));
  vec4 c = getPoint(vec2(xstuff[1], ystuff[2]));
  vec4 d = getPoint(vec2(xstuff[2], ystuff[2]));

  // use perceptual gamma for luminance component
  a.w = pow(a.w, 1.0 / gamma);
  b.w = pow(b.w, 1.0 / gamma);
  c.w = pow(c.w, 1.0 / gamma);
  d.w = pow(d.w, 1.0 / gamma);

  // interpolate
  vec4 gammaLQVresult = NOT(xkeep) * NOT(ykeep) * a +
                        YES(xkeep) * NOT(ykeep) * b +
                        NOT(xkeep) * YES(ykeep) * c +
                        YES(xkeep) * YES(ykeep) * d;

  // change luminance gamma back to linear
  vec4 LQVresult = gammaLQVresult;
  LQVresult.w = pow(gammaLQVresult.w, gamma);

  // convert back to srgb; lqv -> lrgb -> srgb
  return vec4(sqrt(fromLQV(LQVresult)), 1);
}