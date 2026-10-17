#include <video-filter/lcd-monochrome-colors.inc>

// Layout:
// First row: background RGB, then gamma
// Second row: foreground RGB, then output gamme
// Third row: min luminance, max luminance, min opacity, 0
// Last row: grid strength, 0, 0, 0

#if PLATFORM == PLATFORM_GAME_BOY
#define PROFILE GAME_BOY_PROFILE

#elif PLATFORM == PLATFORM_GAME_BOY_POCKET
#define PROFILE GAME_BOY_POCKET_PROFILE

#elif PLATFORM == PLATFORM_GAME_BOY_LIGHT
#define PROFILE GAME_BOY_LIGHT_PROFILE

#elif PLATFORM == PLATFORM_NEO_GEO_POCKET
#define PROFILE NEO_GEO_POCKET_PROFILE

#elif PLATFORM == PLATFORM_WONDERSWAN
#define PROFILE WONDERSWAN_PROFILE

#else
#define PROFILE GAME_BOY_POCKET_PROFILE

#endif