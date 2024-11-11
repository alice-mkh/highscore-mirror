// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.ScreenType {
    UNKNOWN,

    // TV
    NTSC,
    NTSC_2PHASE,
    NTSC_3PHASE,
    PAL,

    // LCD (monochrome)
    GAME_BOY_RAW,
    GAME_BOY_DMG,
    GAME_BOY_POCKET,
    GAME_BOY_LIGHT,
    NEO_GEO_POCKET,
    WONDERSWAN,

    // LCD (color)
    LCD_RGB,
    LCD_BGR,

    GAME_BOY_COLOR,
    GAME_BOY_ADVANCE,
    GAME_BOY_ADVANCE_BACKLIT,
    NINTENDO_DS;

    public string get_filter (TVMode tv_mode) {
        var ntsc_type = tv_mode.get_ntsc_type ();
        var pal_type = tv_mode.get_pal_type ();

        switch (this) {
            case NTSC:
                return @"ntsc-auto-$ntsc_type";
            case NTSC_2PHASE:
                return @"ntsc-2phase-$ntsc_type";
            case NTSC_3PHASE:
                return @"ntsc-3phase-$ntsc_type";
            case PAL:
                return (pal_type == "") ? "pal" : @"pal-$pal_type";

            case GAME_BOY_RAW:
                return "lcd-game-boy";
            case GAME_BOY_DMG:
                return "lcd-game-boy-dmg";
            case GAME_BOY_POCKET:
                return "lcd-game-boy-pocket";
            case GAME_BOY_LIGHT:
                return "lcd-game-boy-light";
            case NEO_GEO_POCKET:
                return "lcd-neo-geo-pocket";
            case WONDERSWAN:
                return "lcd-wonderswan";

            case LCD_RGB:
                return "lcd-rgb";
            case LCD_BGR:
                return "lcd-bgr";

            case GAME_BOY_COLOR:
                return "lcd-game-boy-color";
            case GAME_BOY_ADVANCE:
                return "lcd-game-boy-advance";
            case GAME_BOY_ADVANCE_BACKLIT:
                return "lcd-game-boy-advance-backlit";
            case NINTENDO_DS:
                return "lcd-nintendo-ds";
            case UNKNOWN:
                return "aann";
            default:
                assert_not_reached ();
        }
    }
}
