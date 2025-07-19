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

    public static VideoFilterPlatform from_platform (Hs.Platform platform) {
        switch (platform) {
            case Hs.Platform.ATARI_2600:
                return ATARI_2600;
            case Hs.Platform.ATARI_7800:
                return ATARI_7800;
            case Hs.Platform.ATARI_LYNX:
                return ATARI_LYNX;
            case Hs.Platform.GAME_BOY:
                return GAME_BOY;
            case Hs.Platform.GAME_BOY_ADVANCE:
                return GAME_BOY_ADVANCE;
            case Hs.Platform.GAME_GEAR:
                return GAME_GEAR;
            case Hs.Platform.MASTER_SYSTEM:
                return MASTER_SYSTEM;
            case Hs.Platform.MEGA_DRIVE:
                return MEGA_DRIVE;
            case Hs.Platform.NEO_GEO_POCKET:
                return NEO_GEO_POCKET;
            case Hs.Platform.NES:
                return NES;
            case Hs.Platform.NINTENDO_64:
                return NINTENDO_64;
            case Hs.Platform.NINTENDO_DS:
                return NINTENDO_DS;
            case Hs.Platform.PC_ENGINE:
                return PC_ENGINE;
            case Hs.Platform.PLAYSTATION:
                return PLAYSTATION;
            case Hs.Platform.SEGA_SATURN:
                return SEGA_SATURN;
            case Hs.Platform.SG1000:
                return SG1000;
            case Hs.Platform.SUPER_NES:
                return SUPER_NES;
            case Hs.Platform.VIRTUAL_BOY:
                return VIRTUAL_BOY;
            case Hs.Platform.WONDERSWAN:
                return WONDERSWAN;
            case Hs.Platform.UNKNOWN:
            default:
                return UNKNOWN;
        }
    }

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
                return "lcd-atari-lynx";
            case GAME_BOY_COLOR:
                return "lcd-game-boy-color";
            case GAME_BOY_ADVANCE:
                return "lcd-game-boy-advance";
            case GAME_BOY_ADVANCE_DARK:
                return "lcd-game-boy-advance-dark";
            case GAME_BOY_ADVANCE_AGS101:
                return "lcd-game-boy-advance-ags101";
            case GAME_GEAR:
                return "lcd-game-gear";
            case NEO_GEO_POCKET_COLOR:
                return "lcd-neo-geo-pocket-color";
            case NINTENDO_DS:
                return "lcd-nintendo-ds";
            case NINTENDO_DS_LITE:
                return "lcd-nintendo-ds-lite";
            case WONDERSWAN_COLOR:
                return "lcd-wonderswan-color";

            default:
                return null;
        }
    }
}
