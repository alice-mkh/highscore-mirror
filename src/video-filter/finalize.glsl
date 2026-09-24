#define OVERSCAN_KEEP 0
#define OVERSCAN_BLANK 1
#define OVERSCAN_CLAMP 2

uniform int u_overscanMode;

#ifdef VERTEX

out vec2 cropStart;
out vec2 cropEnd;

void hs_main() {
  vec2 origin, size;

  if (u_cropOverscan && (u_overscan.x > 0.5 || u_overscan.y > 0.5 || u_overscan.z > 0.5 || u_overscan.w > 0.5)) {
    origin = floor(u_overscan.xy * u_sourceSize.xy * u_originalSize.zw);
    size = ceil((u_originalSize.xy - u_overscan.xy - u_overscan.zw) * u_sourceSize.xy * u_originalSize.zw);

    cropStart = (u_overscan.xy + u_originalSize.xy * u_sourceSize.zw) * u_originalSize.zw;
    cropEnd = (u_originalSize.xy - u_overscan.zw - u_originalSize.xy * u_sourceSize.zw) * u_originalSize.zw;
  } else {
    origin = vec2(0.0);
    size = u_sourceSize.xy;

    cropStart = vec2(0.0);
    cropEnd = vec2(1.0);
  }

  v_texCoord = (origin + texCoord * size) * u_sourceSize.zw;
  v_texCoord *= 1.0001;
}

#else

in vec2 cropStart;
in vec2 cropEnd;

uniform float u_opacity;

vec4 hs_main() {
  vec2 uv = v_texCoord;

  if (u_cropOverscan && u_overscanMode == OVERSCAN_KEEP)
    uv = clamp(uv, cropStart, cropEnd);

  return vec4(texture(u_source, uv).rgb, 1.0) * u_opacity;
}

#endif