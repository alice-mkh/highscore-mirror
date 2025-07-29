uniform int SignalType;

#define SIGNAL_COMPOSITE 0
#define SIGNAL_SVIDEO 1
#define SIGNAL_COMPONENT 2
#define SIGNAL_RGB 3

vec4 hs_main() {
  if (SignalType == SIGNAL_COMPOSITE) {
    vec3 yiq = texture(u_source, v_texCoord).xyz;

    if (u_region == REGION_PAL) {
      // Delay-line technique - remove Hanover bars by averaging chroma from
      // the current line and the one above, at the cost of reduced vertical
      // color resolution
      vec2 dy = vec2(0.0, u_originalSize.w);
      vec3 yiq2 = texture(u_source, v_texCoord - dy).xyz;
      yiq.yz = mix(yiq.yz, yiq2.yz, 0.5);
    }

    vec2 colorburst = texture(u_passOutputColorburst, v_texCoord).zw;

    // Re-modulate chroma and subtract it from luma to cancel out crosstalk
    // See https://forums.nesdev.org/viewtopic.php?p=79812#p79812
    vec2 chroma = yiq.yz * colorburst;
    yiq.x -= chroma.x + chroma.y;

    return vec4(yiq, 0.0);
  }

  return texture(u_source, v_texCoord);
}