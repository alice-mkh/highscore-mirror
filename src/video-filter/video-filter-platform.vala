// This file is part of Highscore. License: GPL-3.0-or-later

[Flags]
public enum Highscore.VideoFilterCategory {
    CONSOLE,
    HANDHELD,
    ALL = CONSOLE | HANDHELD;

    public static VideoFilterCategory? from_string (string str) {
        if (str == "console")
            return CONSOLE;

        if (str == "handheld")
            return HANDHELD;

        return null;
    }
}

public enum Highscore.VideoFilterPlatform {
    UNKNOWN = -1,
    ATARI_2600,
    ATARI_7800,
    ATARI_LYNX,
    GAME_BOY,
    GAME_BOY_POCKET,
    GAME_BOY_LIGHT,
    GAME_BOY_COLOR,
    GAME_BOY_ADVANCE,
    GAME_BOY_ADVANCE_AGS101,
    GAME_BOY_ADVANCE_DARK,
    GAME_GEAR,
    MASTER_SYSTEM,
    MEGA_DRIVE,
    MEGA_DRIVE_32X,
    NEO_GEO_POCKET,
    NEO_GEO_POCKET_COLOR,
    NES,
    NINTENDO_64,
    NINTENDO_DS,
    NINTENDO_DS_LITE,
    PC_ENGINE,
    PLAYSTATION,
    SEGA_SATURN,
    SG1000,
    SUPER_NES,
    VIRTUAL_BOY,
    WONDERSWAN,
    WONDERSWAN_COLOR;

    public VideoFilterCategory get_category () {
        switch (this) {
            case ATARI_2600:
            case ATARI_7800:
            case MASTER_SYSTEM:
            case MEGA_DRIVE:
            case MEGA_DRIVE_32X:
            case NES:
            case NINTENDO_64:
            case PC_ENGINE:
            case PLAYSTATION:
            case SEGA_SATURN:
            case SG1000:
            case SUPER_NES:
                return CONSOLE;

            case ATARI_LYNX:
            case GAME_BOY:
            case GAME_BOY_POCKET:
            case GAME_BOY_LIGHT:
            case GAME_BOY_COLOR:
            case GAME_BOY_ADVANCE:
            case GAME_BOY_ADVANCE_AGS101:
            case GAME_BOY_ADVANCE_DARK:
            case GAME_GEAR:
            case NEO_GEO_POCKET:
            case NEO_GEO_POCKET_COLOR:
            case NINTENDO_DS:
            case NINTENDO_DS_LITE:
            case WONDERSWAN:
            case WONDERSWAN_COLOR:
                return HANDHELD;

            case VIRTUAL_BOY:
            case UNKNOWN:
                return HANDHELD;

            default:
                assert_not_reached ();
        }
    }

    public string? get_lcd_filter () {
        switch (this) {
            case GAME_BOY:
                return "lcd-game-boy-dmg";
            case GAME_BOY_POCKET:
                return "lcd-game-boy-pocket";
            case GAME_BOY_LIGHT:
                return "lcd-game-boy-light";
            case NEO_GEO_POCKET:
                return "lcd-neo-geo-pocket";
            case WONDERSWAN:
                return "lcd-wonderswan";

            case ATARI_LYNX:
            case GAME_BOY_COLOR:
            case GAME_BOY_ADVANCE:
            case GAME_BOY_ADVANCE_DARK:
            case GAME_BOY_ADVANCE_AGS101:
            case NEO_GEO_POCKET_COLOR:
            case NINTENDO_DS:
            case NINTENDO_DS_LITE:
            case WONDERSWAN_COLOR:
                return "lcd-color";
            case GAME_GEAR:
                return "lcd-game-gear";

            default:
                return null;
        }
    }

    public string get_macro_name () {
        switch (this) {
            case ATARI_2600:
                return "ATARI_2600";
            case ATARI_7800:
                return "ATARI_7800";
            case ATARI_LYNX:
                return "ATARI_LYNX";
            case GAME_BOY:
                return "GAME_BOY";
            case GAME_BOY_POCKET:
                return "GAME_BOY_POCKET";
            case GAME_BOY_LIGHT:
                return "GAME_BOY_LIGHT";
            case GAME_BOY_COLOR:
                return "GAME_BOY_COLOR";
            case GAME_BOY_ADVANCE:
                return "GAME_BOY_ADVANCE";
            case GAME_BOY_ADVANCE_AGS101:
                return "GAME_BOY_ADVANCE_AGS101";
            case GAME_BOY_ADVANCE_DARK:
                return "GAME_BOY_ADVANCE_DARK";
            case GAME_GEAR:
                return "GAME_GEAR";
            case MASTER_SYSTEM:
                return "MASTER_SYSTEM";
            case MEGA_DRIVE:
                return "MEGA_DRIVE";
            case MEGA_DRIVE_32X:
                return "MEGA_DRIVE_32X";
            case NEO_GEO_POCKET:
                return "NEO_GEO_POCKET";
            case NEO_GEO_POCKET_COLOR:
                return "NEO_GEO_POCKET_COLOR";
            case NES:
                return "NES";
            case NINTENDO_64:
                return "NINTENDO_64";
            case NINTENDO_DS:
                return "NINTENDO_DS";
            case NINTENDO_DS_LITE:
                return "NINTENDO_DS_LITE";
            case PC_ENGINE:
                return "PC_ENGINE";
            case PLAYSTATION:
                return "PLAYSTATION";
            case SEGA_SATURN:
                return "SEGA_SATURN";
            case SG1000:
                return "SG1000";
            case SUPER_NES:
                return "SUPER_NES";
            case VIRTUAL_BOY:
                return "VIRTUAL_BOY";
            case WONDERSWAN:
                return "WONDERSWAN";
            case WONDERSWAN_COLOR:
                return "WONDERSWAN_COLOR";
            case UNKNOWN:
                return "";
            default:
                assert_not_reached ();
        }
    }
}
