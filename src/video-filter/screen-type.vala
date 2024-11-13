// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.ScreenType {
    UNKNOWN,

    // NTSC
    NTSC_ATARI,
    NTSC_NES,
    NTSC_SUPER_NES,
    NTSC_NINTENDO_64,
    NTSC_PC_ENGINE,
    NTSC_PLAYSTATION,
    NTSC_SEGA_8BIT,
    NTSC_MEGA_DRIVE,
    NTSC_SEGA_SATURN,

    // PAL
    PAL,

    // LCD (monochrome)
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

    public string get_filter () {
        switch (this) {
            case NTSC_ATARI:
                return "ntsc-atari";
            case NTSC_NES:
                return "ntsc-nes";
            case NTSC_SUPER_NES:
                return "ntsc-super-nes";
            case NTSC_NINTENDO_64:
                return "ntsc-nintendo-64";
            case NTSC_PC_ENGINE:
                return "ntsc-pc-engine";
            case NTSC_PLAYSTATION:
                return "ntsc-playstation";
            case NTSC_SEGA_8BIT:
                return "ntsc-sega-8bit";
            case NTSC_MEGA_DRIVE:
                return "ntsc-mega-drive";
            case NTSC_SEGA_SATURN:
                return "ntsc-sega-saturn";

            case PAL:
                return "pal";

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
