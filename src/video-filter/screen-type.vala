// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.ScreenType {
    UNKNOWN,
    NTSC_3PHASE,
    NTSC_2PHASE,
    PAL,
    LCD_DOTMATRIX,
    LCD_RGB,
    LCD_BGR,
    LCD_GAME_BOY_COLOR,
    LCD_GAME_BOY_ADVANCE,
    LCD_NINTENDO_DS,
    NEO_GEO_POCKET;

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
            case LCD_DOTMATRIX:
                return "lcd-dotmatrix";
            case LCD_RGB:
                return "lcd-color-rgb";
            case LCD_BGR:
                return "lcd-color-bgr";
            case LCD_GAME_BOY_COLOR:
                return "lcd-color-gbc";
            case LCD_GAME_BOY_ADVANCE:
                return "lcd-color-gba";
            case LCD_NINTENDO_DS:
                return "lcd-color-nds";
            case NEO_GEO_POCKET:
                return "neo-geo-pocket";
            case UNKNOWN:
                return "aann";
            default:
                assert_not_reached ();
        }
    }
}
