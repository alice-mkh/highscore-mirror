// This file is part of Highscore. License: GPL-3.0-or-later

// Layout:
// First row: background RGB, then gamma
// Second row: foreground RGB, then output gamme
// Third row: min luminance, max luminance, min opacity, 0
// Last row: grid strength, 0, 0, 0

const mat4 GAME_BOY_PROFILE = mat4(
  139.0 / 255.0, 154.0 / 255.0,   8.0 / 255.0, 1.6, // 8b9a08
   41.0 / 255.0,  65.0 / 255.0,  57.0 / 255.0, 1.0, // 294139
  0.0,           1.0,           0.25,          0.0,
  0.5,           0.0,           0.0,           0.0
);

const mat4 GAME_BOY_POCKET_PROFILE = mat4(
  110.0 / 255.0, 141.0 / 255.0, 113.0 / 255.0, 1.6, // 6e8d71
   23.0 / 255.0,  40.0 / 255.0,  19.0 / 255.0, 1.0, // 172813
  0.0,           1.0,           0.0,           0.0,
  0.5,           0.0,           0.0,           0.0
);

const mat4 GAME_BOY_LIGHT_PROFILE = mat4(
    0.0 / 255.0, 226.0 / 255.0, 245.0 / 255.0, 1.6, // 00e2f5
    0.0 / 255.0, 137.0 / 255.0, 124.0 / 255.0, 1.0, // 00897c
  0.0,           1.0,           0.1,           0.0,
  0.25,          0.0,           0.0,           0.0
);

const mat4 NEO_GEO_POCKET_PROFILE = mat4(
  136.0 / 255.0, 152.0 / 255.0, 137.0 / 255.0, 1.6, // 889889
   42.0 / 255.0,  42.0 / 255.0,  38.0 / 255.0, 1.0, // 2a2a26
   16.0 / 255.0, 1.0,           0.0,           0.0,
  0.25,          0.0,           0.0,           0.0
);

const mat4 WONDERSWAN_PROFILE = mat4(
  111.0 / 255.0, 136.0 / 255.0, 106.0 / 255.0, 0.8, // 6f886a
   34.0 / 255.0,  35.0 / 255.0,  27.0 / 255.0, 1.0, // 22231b
  0.0,           1.0,           0.1,           0.0,
  0.5,           0.0,           0.0,           0.0
);

vec4 apply_colors(vec4 rgba, mat4 profile) {
  vec3 bg_color = profile[0].xyz;
  vec3 fg_color = profile[1].xyz;
  float gamma = profile[0].w;
  float out_gamma = profile[1].w;
  float min_luminance = profile[2].x;
  float max_luminance = profile[2].y;
  float min_opacity = profile[2].z;

  float luminance = dot(rgba.rgb, vec3(0.299, 0.587, 0.114));
  luminance = clamp(luminance, min_luminance, max_luminance);
  luminance = (luminance - min_luminance) / (max_luminance - min_luminance);

  float opacity = 1.0 - luminance;
  opacity = pow(opacity, 1.0 / gamma);
  opacity = mix(min_opacity, 1.0, opacity);

  vec3 color = mix(bg_color, fg_color, opacity);

  return vec4(color, rgba.a);
}