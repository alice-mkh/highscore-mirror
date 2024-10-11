// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.ScreenType {
    UNKNOWN,

    // TV
    NTSC_3PHASE,
    NTSC_2PHASE,
    PAL,

    // Handhelds (generic)
    LCD_RGB,
    LCD_BGR,

    // Handhelds (specific)
    LCD_GAME_BOY_COLOR,
    LCD_GAME_BOY_ADVANCE,
    LCD_GAME_BOY_ADVANCE_BACKLIT,
    LCD_NINTENDO_DS;

    public string get_filter (TVMode tv_mode) {
        var ntsc_type = tv_mode.get_ntsc_type ();
        var pal_type = tv_mode.get_pal_type ();

        switch (this) {
            case NTSC_3PHASE:
                return @"ntsc-3phase-$ntsc_type";
            case NTSC_2PHASE:
                return @"ntsc-2phase-$ntsc_type";
            case PAL:
                return (pal_type == "") ? "pal" : @"pal-$pal_type";
            case LCD_RGB:
                return "lcd-color-rgb";
            case LCD_BGR:
                return "lcd-color-bgr";
            case LCD_GAME_BOY_COLOR:
                return "lcd-color-gbc";
            case LCD_GAME_BOY_ADVANCE:
                return "lcd-color-gba";
            case LCD_GAME_BOY_ADVANCE_BACKLIT:
                return "lcd-color-gba-backlit";
            case LCD_NINTENDO_DS:
                return "lcd-color-ds";
            case UNKNOWN:
                return "aann";
            default:
                assert_not_reached ();
        }
    }
}
