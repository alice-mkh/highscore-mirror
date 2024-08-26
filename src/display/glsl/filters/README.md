# Available uniforms:

```glsl
uniform vec2 u_textureSize; // Source texture size
uniform vec2 u_targetSize; // Output size
```

# Default fragment shader inputs:

```glsl
vec2 uv; // Texture coords in [0-1] range
```

# Helper functions

```glsl
vec4 hs_texture(vec2 uv); // Get the source texture
```

# Minimal shader:

```glsl
#ifdef VERTEX

void hs_main() {
}

#else // FRAGMENT

vec4 hs_main() {
  return hs_texture(uv);
}

#endif
```

The main function in both shaders is called `hs_main()`.

For vertex shader the gl position and `uv` are calculated automatically, so
filters only need to calculate custom parameters to pass to the fragment shader.

Fragment shader returns the resulting color directly from `hs_main()`.
