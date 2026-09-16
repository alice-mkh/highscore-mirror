#define SCANLINE_WEIGHT 0.2
#define MASK_BRIGHTNESS_DARK 0.2
#define MASK_BRIGHTNESS_BRIGHT 0.8
#define WARP vec2(0.0, 0.02)

#define TV_ASPECT_RATIO (4.0 / 3.0)

#define LINE_MIN_HEIGHT (4.0 / 3.0)
#define LINE_MAX_HEIGHT (8.0 / 3.0)

#define MASK_OPACITY_MIN_HEIGHT 800.0
#define MASK_OPACITY_MAX_HEIGHT 1050.0

#define REVERSE_LERP(x,a,b) (((x)-(a))/((b)-(a)))

#define MASK_NONE 0
#define MASK_DOT 1
#define MASK_SLOT 2
#define MASK_APERTURE 3