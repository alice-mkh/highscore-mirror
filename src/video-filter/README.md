# Description file example:

```ini
# An example filter description. Every filter must have the [Metadata] group,
# 1 or more pass groups, 0 or more texture groups and 0 or more settings groups

[Metadata]

# Filter name (translatable)
Name=Example

# Set to true if this shader is internal and shouldn't be shown in the UI, other than about dialog
# Custom filters should not use this
# Internal=false

# An internal name, shown in about dialog (translatable)
# If multiple filters have the same name, only one will be shown i
# InternalName=Example

# Which categories to display this filter for. For example, a CRT filter should only be shown for
# consoles and not handhelds. Possible values are "console" and "handheld".
Categories=console;handheld;

# List of authors, separated with semicolons. If not present, the information will not be shown
Authors=Jane Doe;

# Copyright info, list of lines separated with semicolons. If not present, the information will not be shown
Copyright=Copyright (C) 2024 Jane Doe;

# SPDX license identifier. Supported licenses:
#   GPL-2.0-only, GPL-3.0-only, LGPL-3.0-only, LGPL-2.1-only, AGPL-3.0-only,
#   GPL-2.0-or-later, GPL-3.0-or-later, LGPL-2.1-or-later, LGPL-3.0-or-later,
#   AGPL-3.0-or-later, 0BSD, BSD-2-Clause, BSD-3-Clause, MIT, Artistic-2.0,
#   Apache-2.0, MPL-2.0
# For other licences, or multi-licensing, use LicensePath instead
License=GPL-3.0-or-later

# Custom license path. Use if the license isn't in the list above
# LicensePath=example.license

# Link to the original shader(s) if they are ported from elsewhere, separated with semicolons
Sources=https://example.org;

# Number of history frames to pass to the shaders. If not specified, assume 0 frames
# HistoryFrames=2

# How to handle overscan area before the first pass:
#  - "keep" - leave it untouched
#  - "blank" - replace it with black pixels
#  - "clamp" - clamp the texture coordinates within the visible area
# Overscan=clamp

# Whether to automatically deinterlace the output. If set to false, the
# deinterlace preference will be inactive for this filter, and interlaced input
# will have the two fields separated and stacked vertically. It's the filter's
# responsibility to deinterlace it itself. This is intended for filters that
# emulate a CRT display.
# Deinterlace=true

# By default, deinterlacing is done before the first pass. This key allows to
# delay it until later, only doing it after the specified pass. This key can only
# be used if Deinterlace is not set to false, and the specified pass, as well as
# all the preceding passes, have Height=100%, as the buffer height must be
# unchanged from the input.
# DeinterlaceAfter=example

# If present, the default deinterlacing is disabled and instead it will be done
# by the specified pass. The pass will have a few extra uniforms defined for it,
# see the uniforms section.
# DeinterlacePass=example

# Specifies the number of frames the pass specified in DeinterlacePass will
# receive. Can only be specified together with DeinterlacePass.
# DeinterlaceFrames=1

# Whether to apply color correction to the output for handheld LCD games. If set
# to false, the color correction preference will be inactive for this filter,
# and the filter is expected to apply it itself.
# ColorCorrection=true

# Whether the filter needs to be aware of the overlay menu blur. If set to true,
# the u_blurred uniform can be used, and it will be set to true when the menu is
# open. Use this if you get Moiré pattern in the menu, like with CRT filters.
# HandleBlur=false

# Whether to handle grayscale for console games when they don't have a
# colorburst. If not, the filter is supposed to handle it itself, via the
# u_colorburst uniform.
# Grayscale=true

# Number of shader passes. Add a [Pass N] group for each of them, see [Pass 1]
# below for an example. If not present, assume 1 pass
# Passes=1

# Keys that start from "Uniform" define uniforms, defined to all passes at once
# Uniforms can be defined within the individual passes as well.
# Supported types: bool, int, float, vec2, vec3, vec4
# bool values can be: true, false
# float values must have a point, otherwise it will be interpreted as int
# vector types must have float components
# Uniform BoolValue = true
# Uniform IntValue = 10
# Uniform FloatValue = 0.1
# Uniform Vec2Value = vec2(1.0, 2.0)
# Uniform Vec3Value = vec3(-1.0, 0.0, 1.0)
# Uniform Vec4Value = vec4(1.0, 1.0, 1.0, 1.0)

# Keys that start from "Define" define macros, as follows:
# Define NAME=value

# Data for the first pass
[Pass 1]

# Name of the pass - allows the pass output to be referenced in future passes by name
# Names must be unique between different passes
# Name=Example

# Width of the output: "fill" to fill the entire width, a percentage of the
# source width or an absolute value ending in px. Examples: fill, 200%, 1024px
# Width=fill

# Minimum and maximum width of the output, can only be used when the width is a
# percentage. Must be defined in pixels. If not specified or set to "none",
# there are no limits
# MinWidth=256px
# MaxWidth=1280px

# Height of the output: "fill" to fill the entire height, a percentage of the
# source height or an absolute value ending in px. Examples: fill, 200%, 1024px
# Height=fill

# Minimum and maximum height of the output, can only be used when the height is
# a percentage. Must be defined in pixels. If not specified or set to "none",
# there are no limits
# MinHeight=256px
# MaxHeight=1280px

# Filter of the source texture. Values: "nearest" (pixelated) or "linear" (blurred)
# Filter=nearest

# Wrap mode of the source texture, determines how sampling it outside the [0-1] range is handled
# Values: "border" (use a border color), "edge" (clamp texture coordinates), repeat" (repeat the texture)
# Wrap=border

# Format of the output texture. Values: "rgba8", "rgb10a2", "rgba12", "rgba16", "rgba16f", "rgba32f"
# Only change the format if you need higher quality than the default format
# Format=rgba8

# The number of frames before phase is reset to 0
# Modulo=300

# Relative path to the vertex shader. If omitted, uses a minimal shader
# Vertex=example.vs

# Relative path to the fragment shader. If omitted, uses a minimal shader
# Fragment=example.fs

# Keys that start from "Uniform" define uniforms, like in the [Metadata] group.
# If both a global and a per-pass uniform are defined, the latter has priority.
# Supported types: bool, int, float, vec2, vec3, vec4
# bool values can be: true, false
# float values must have a point, otherwise it will be interpreted as int
# vector types must have float components
# Uniform BoolValue = true
# Uniform IntValue = 10
# Uniform FloatValue = 0.1
# Uniform Vec2Value = vec2(1.0, 2.0)
# Uniform Vec3Value = vec3(-1.0, 0.0, 1.0)
# Uniform Vec4Value = vec4(1.0, 1.0, 1.0, 1.0)

# Keys that start from "Define" define macros, as follows:
# Define NAME=value


# Data for a texture with the name Example
[Texture Example]

# Relative path to the image file
Path=example.png

# Filter of the texture. Values: "nearest" (pixelated) or "linear" (blurred)
# Filter=nearest

# Wrap mode of the texture, determines how sampling it outside the [0-1] range is handled
# Values: "border" (use a border color), "edge" (clamp texture coordinates), repeat" (repeat the texture)
# Wrap=border


# Data for a setting for the uniform BoolExample
[Setting BoolExample]

# Setting name (translatable)
Name=Example Boolean Setting

# Setting description (translatable)
Description=This setting will be presented as a switch

# Whether the setting starts a section. Always true for the first setting
# StartsSection=false

# The title to use for the section (translatable). Ignored if the setting doesn't start a section
SectionTitle=Example Section 1

# Type of the setting. Possible types: bool, float, int, enum
Type=bool

# Default value for a boolean setting
Default=false


# Data for a setting for the uniform FloatExample
[Setting FloatExample]
Name=Example Float Setting
Description=This setting will be presented as a slider
Type=float

# Presentation of this setting. Can be 'slider' or 'spin-button', defaults to slider
# Presentation=slider

# Default value
Default=0.0

# Minimum and maximum values
Minimum=-1.0
Maximum=1.0

# Step increment value
Step=0.1


# Data for a setting for the uniform IntExample
[Setting IntExample]
Name=Example Int Setting
Description=This setting will be presented as a spin button
StartsSection=true
SectionTitle=Example Section 2
Type=int

# Presentation of this setting. Can be 'slider' or 'spin-button', defaults to slider
Presentation=spin-button

# Default value
Default=200

# Minimum and maximum values
Minimum=100
Maximum=500

# Step increment value
Step=10


# Data for a setting for the uniform EnumExample
[Setting EnumExample]
Name=Example Enum Setting
Description=This setting will be presented as a dropdown
Type=enum

# Default value
Default=foo

# List of values corresponding uniform values [0, 1, 2], separated with semicolons
Values=foo;bar;baz;

# Human-readable name for each value, separated with semicolons (translatable)
ValueNames=Foo;Bar;Baz;
```

# Preprocessor

In addition to standard directives like `#define`, `#include` is supported. It's
used as follows:

```glsl
#include "relative_path.inc"
```

Alternatively, it's possible to include data from GResources, relative to the
base path, as follows:

```glsl
#include <style.css>
```

This is only useful for internal filters, for reducing code duplication. There
is no documentation, nor guarantees on which resources are provided.

# Uniforms

These uniforms are always available both from the vertex and fragment shader.

```glsl
// All of the vec4 u_*Size uniforms contain the following values:
// width, height, 1.0 / width, 1.0 / height

// Original texture
uniform sampler2D u_original;
uniform vec4 u_originalSize;

// Source texture for this pass - same as original texture for the first pass,
// output of the previous pass for later passes
uniform sampler2D u_source;
uniform vec4 u_sourceSize;

// Output size for this pass
uniform vec4 u_outputSize;

// Final viewport size after the last pass
uniform vec4 u_viewportSize;

// Output from the previous passes can be accessed by their name. For example,
// if a pass is called Example, the texture is u_passOutputExample and the size
// is u_passOutputExampleSize
uniform sampler2D u_passOutputNAME;
uniform vec4 u_passOutputNAMESize;

// Frame history. u_history1 corresponds to the previous frame, u_history2 to
// the one before that and so on. The number of available frames is determined
// by the HistoryFrames value in the metadata
uniform sampler2D u_historyN;
uniform vec4 u_historyNSize;

// External textures, accessed by the name. For example, [Texture Example]
// corresponds to u_textureExample and u_textureExampleSize
uniform sampler2D u_textureNAME;
uniform vec4 u_textureNAMESize;

// A number that is incremented every frame until it reaches `Modulo`,
// then resets to 0
uniform int u_phase;

// Aspect ratio of the game screen
uniform float u_aspectRatio;

// Screen rotation, in radians
uniform float u_rotationAngle;

// Overscan area size in pixels, in the following order: left, top, right, bottom
// Available even when overscan is not being cropped
uniform vec4 u_overscan;

// Whether the "Crop Overscan" preference is on
uniform bool u_cropOverscan;

// Colorburst for the current frame, as a vector with the following values:
// x: how many pixels fit into a single chroma cycle (cycle length)
// y: how much the colorburst phase shifts between each line (line offset)
// z: how much is colorburst phase shifted for the entire frame (frame offset)
// Cycle length can be 0 for systems that don't produce TV signals, or negative
// when the colorburst is disabled (so the output is in grayscale)
// Filters that wish to handle colorburst will likely want to set Grayscale=false
uniform vec3 u_colorburst;

// Scale factor of the viewport - e.g. 1.0 on LoDPI systems and 2.0 on HiDPI
uniform float u_scaleFactor;

// Current region. Possible values: REGION_NTSC, REGION_PAL, REGION_UNKNOWN
uniform int u_region;

// Current audio level. Can be used to create audio visualization
uniform float u_audioLevel;

// Whether the overlay menu is open. Only available if HandleBlur=true is set.
uniform bool u_blurred;
```

# Macros

These macros are available from both vertex and fragment shaders:

```
// Current platform. Only one of the following macros will be defined at a time:
#define PLATFORM_IS_ATARI_2600
#define PLATFORM_IS_ATARI_7800
#define PLATFORM_IS_ATARI_LYNX,
#define PLATFORM_IS_GAME_BOY
#define PLATFORM_IS_GAME_BOY_POCKET
#define PLATFORM_IS_GAME_BOY_LIGHT,
#define PLATFORM_IS_GAME_BOY_COLOR
#define PLATFORM_IS_GAME_BOY_ADVANCE,
#define PLATFORM_IS_GAME_BOY_ADVANCE_AGS101
#define_PLATFORM_IS_GAME_BOY_ADVANCE_DARK,
#define PLATFORM_IS_GAME_GEAR
#define PLATFORM_IS_MASTER_SYSTEM
#define PLATFORM_IS_MEGA_DRIVE,
#define PLATFORM_IS_MEGA_DRIVE_32X
#define PLATFORM_IS_NEO_GEO_POCKET,
#define PLATFORM_IS_NEO_GEO_POCKET_COLOR
#define PLATFORM_IS_NES
#define PLATFORM_IS_NINTENDO_64,
#define PLATFORM_IS_NINTENDO_DS
#define PLATFORM_IS_NINTENDO_DS_LITE
#define PLATFORM_IS_PC_ENGINE,
#define PLATFORM_IS_PLAYSTATION
#define PLATFORM_IS_SEGA_SATURN
#define PLATFORM_IS_SG1000,
#define PLATFORM_IS_SUPER_NES
#define PLATFORM_IS_VIRTUAL_BOY
#define PLATFORM_IS_WONDERSWAN,
#define PLATFORM_IS_WONDERSWAN_COLOR
```

# Deinterlace pass uniforms

If `DeinterlacePass` is specified, the following uniforms are available as well:

```
// Previous pass history across frames. u_source1 corresponds to the previous
// frame, u_source2 to the one before that and so on. The number of available
// frames is determined by the DeinterlaceFrames value in the metadata.
// In addition, u_source0 is available as an equivalent of u_source.
uniform sampler2D u_sourceN;
uniform vec4 u_sourceNSize;

// Whether the output is interlaced
uniform bool u_interlaced;

// Dominant field for interlaced output. 0 means odd field, 1 - even field
// Will be set to FIELD_ODD for progressive output
#define FIELD_ODD 0
#define FIELD_EVEN 1
uniform int u_field;

// Whether the Blend Frames option is on
uniform bool u_blendFrames;
```

# Vertex shader

The position and `v_texCoord` are calculated automatically, so filters only need
to calculate custom parameters to pass to the fragment shader.

## Additional uniforms

```glsl
uniform mat4 u_mvp; // The transform matrix for this screen
```

## Inputs

```glsl
in vec2 position; // Vertex position
in vec2 texCoord; // Texture coordinates in [0-1] range
```

## Outputs

```glsl
out vec2 v_texCoord; // Texture coordinates in [0-1] range
```

## Minimal implementation

If a vertex shader is not specified, the following will be used:

```glsl
void hs_main() {}
```

## Overriding default values

The default value are calculated as follows. Filters are allowed to change them
from `hs_main()`, though it's rarely needed.

```glsl
  v_texCoord = texCoord;
  gl_Position = u_mvp * vec4(position, 0, 1);
```

# Fragment shader

## Inputs:

```glsl
in vec2 v_texCoord; // Texture coordinates in [0-1] range
```

## Minimal implementation

If a vertex shader is not specified, the following will be used:

```glsl
vec4 hs_main() {
  return texture(u_source, v_texCoord);
}
```

Fragment shader returns the resulting color directly from `hs_main()`.
