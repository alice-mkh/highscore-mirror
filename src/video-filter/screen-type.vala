// This file is part of Highscore. License: GPL-3.0-or-later

public abstract class Highscore.ScreenType : Object {
    public abstract VideoFilterCategory get_category ();

    public abstract VideoFilterPlatform get_platform ();

    public virtual string? get_lcd_filter () {
        return null;
    }

    public virtual string? get_rgb_filter () {
        return null;
    }

    public virtual string? get_rgb_crt_filter () {
        return null;
    }

    public virtual string? get_composite_filter () {
        return null;
    }

    public virtual string? get_composite_crt_filter () {
        return null;
    }

    public virtual bool warp_pointer (
        bool enable_crt,
        float width,
        float height,
        float aspect_ratio,
        Hs.Border overscan,
        float x,
        float y,
        out float out_x,
        out float out_y
    ) {
        out_x = -1;
        out_y = -1;
        return false;
    }

    public string? get_effective_filter (string console_name, string handheld_name) {
        var category = get_category ();

        string name;

        if (category == CONSOLE)
            name = console_name;
        else if (category == HANDHELD)
            name = handheld_name;
        else
            assert_not_reached ();

        if (name == "antialiased")
            return "aann";

        if (name == "sharp")
            return "nearest";

        if (name == "blurry")
            return "bicubic";

        if (name == "smooth")
            return "xbrz";

        if (name == "lcd")
            return get_lcd_filter ();

        if (name == "rgb")
            return get_rgb_filter ();

        if (name == "rgb-crt")
            return get_rgb_crt_filter ();

        if (name == "composite")
            return get_composite_filter ();

        if (name == "composite-crt")
            return get_composite_crt_filter ();

        return name;
    }
}

public class Highscore.OtherScreenType : ScreenType {
    public enum Variant {
        VIRTUAL_BOY,
        UNKNOWN,
    }

    public Variant variant { get; construct; }

    public OtherScreenType (Variant variant) {
        Object (variant: variant);
    }

    public override VideoFilterCategory get_category () {
        return HANDHELD;
    }

    public override VideoFilterPlatform get_platform () {
        switch (variant) {
            case VIRTUAL_BOY:
                return VIRTUAL_BOY;
            case UNKNOWN:
                return UNKNOWN;
            default:
                assert_not_reached ();
        }
    }

    public override string? get_lcd_filter () {
        return "aann";
    }
}

public class Highscore.LCDScreenType : ScreenType {
    public enum Variant {
        // Monochrome
        GAME_BOY_DMG,
        GAME_BOY_POCKET,
        GAME_BOY_LIGHT,
        NEO_GEO_POCKET,
        WONDERSWAN,

        // Color
        ATARI_LYNX,
        GAME_BOY_COLOR,
        GAME_BOY_ADVANCE,
        GAME_BOY_ADVANCE_DARK,
        GAME_BOY_ADVANCE_AGS101,
        GAME_GEAR,
        NEO_GEO_POCKET_COLOR,
        NINTENDO_DS,
        NINTENDO_DS_LITE,
        WONDERSWAN_COLOR,
    }

    public Variant variant { get; construct; }

    public LCDScreenType (Variant variant) {
        Object (variant: variant);
    }

    public override VideoFilterCategory get_category () {
        return HANDHELD;
    }

    public override VideoFilterPlatform get_platform () {
        switch (variant) {
            case ATARI_LYNX:
                return ATARI_LYNX;
            case GAME_BOY_DMG:
                return GAME_BOY;
            case GAME_BOY_POCKET:
                return GAME_BOY_POCKET;
            case GAME_BOY_LIGHT:
                return GAME_BOY_LIGHT;
            case GAME_BOY_COLOR:
                return GAME_BOY_COLOR;
            case GAME_BOY_ADVANCE:
                return GAME_BOY_ADVANCE;
            case GAME_BOY_ADVANCE_DARK:
                return GAME_BOY_ADVANCE_DARK;
            case GAME_BOY_ADVANCE_AGS101:
                return GAME_BOY_ADVANCE_AGS101;
            case GAME_GEAR:
                return GAME_GEAR;
            case NEO_GEO_POCKET:
                return NEO_GEO_POCKET;
            case NEO_GEO_POCKET_COLOR:
                return NEO_GEO_POCKET_COLOR;
            case NINTENDO_DS:
                return NINTENDO_DS;
            case NINTENDO_DS_LITE:
                return NINTENDO_DS_LITE;
            case WONDERSWAN:
                return WONDERSWAN;
            case WONDERSWAN_COLOR:
                return WONDERSWAN_COLOR;
            default:
                assert_not_reached ();
        }
    }

    public override string? get_lcd_filter () {
        switch (variant) {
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
                assert_not_reached ();
        }
    }
}

public class Highscore.CRTScreenType : ScreenType {
    public enum Variant {
        ATARI_2600,
        ATARI_7800,
        NES,
        SUPER_NES,
        NINTENDO_64,
        SG1000,
        MASTER_SYSTEM,
        MEGA_DRIVE,
        MEGA_DRIVE_32X,
        SEGA_SATURN,
        PC_ENGINE,
        PLAYSTATION,
    }

    public Hs.Region region { get; construct; }
    public Variant variant { get; construct; }

    public CRTScreenType (Hs.Region region, Variant variant) {
        Object (region: region, variant: variant);
    }

    private string get_region_name () {
        switch (region) {
            case NTSC:
                return "ntsc";
            case PAL:
                return "pal";
            case UNKNOWN:
                return "ntsc";
            default:
                assert_not_reached ();
        }
    }

    private string? get_variant_name () {
        switch (variant) {
            case ATARI_2600:
                return "atari-2600";
            case ATARI_7800:
                return "atari-7800";
            case NES:
                return "nes";
            case SUPER_NES:
                return "super-nes";
            case SG1000:
            case MASTER_SYSTEM:
                return "sega-8bit";
            case MEGA_DRIVE:
                return "mega-drive";
            case MEGA_DRIVE_32X:
                return "sega-32x";
            case SEGA_SATURN:
                return "sega-saturn";
            case NINTENDO_64:
            case PC_ENGINE:
            case PLAYSTATION:
                return null;
            default:
                assert_not_reached ();
        }
    }

    private string get_composite_name () {
        var region_name = get_region_name ();
        var variant_name = get_variant_name ();

        if (variant_name == null)
            return region_name;

        return @"$region_name-$variant_name";
    }

    public override VideoFilterCategory get_category () {
        return CONSOLE;
    }

    public override VideoFilterPlatform get_platform () {
        switch (variant) {
            case ATARI_2600:
                return ATARI_2600;
            case ATARI_7800:
                return ATARI_7800;
            case NES:
                return NES;
            case SUPER_NES:
                return SUPER_NES;
            case NINTENDO_64:
                return NINTENDO_64;
            case SG1000:
                return SG1000;
            case MASTER_SYSTEM:
                return MASTER_SYSTEM;
            case MEGA_DRIVE:
                return MEGA_DRIVE;
            case MEGA_DRIVE_32X:
                return MEGA_DRIVE_32X;
            case SEGA_SATURN:
                return SEGA_SATURN;
            case PC_ENGINE:
                return PC_ENGINE;
            case PLAYSTATION:
                return PLAYSTATION;
            default:
                assert_not_reached ();
        }
    }

    public override string? get_rgb_filter () {
        return "rgb";
    }

    public override string? get_rgb_crt_filter () {
        return "crt-rgb";
    }

    public override string? get_composite_filter () {
        return get_composite_name ();
    }

    public override string? get_composite_crt_filter () {
        var composite = get_composite_name ();

        return @"crt-$composite";
    }

    public override bool warp_pointer (
        bool enable_crt,
        float width,
        float height,
        float aspect_ratio,
        Hs.Border overscan,
        float x,
        float y,
        out float out_x,
        out float out_y
    ) {
        if (!enable_crt) {
            out_x = -1;
            out_y = -1;
            return false;
        }

        // Adapted from CRT-Cyclon shader
        // See warp() in data/filters/shared/crt-cyclon/crt-cyclon.fs
        const float TV_ASPECT_RATIO = 4.0f / 3.0f;
        const float WARP_X = 0.01f;
        const float WARP_Y = 0.02f;

        Graphene.Vec2 coords = {}, vec = {}, letterboxing = {}, overscan_multiplier = {};

        coords.init (x, y);

        if (aspect_ratio > TV_ASPECT_RATIO)
            letterboxing.init (1, TV_ASPECT_RATIO / aspect_ratio);
        else
            letterboxing.init (aspect_ratio / TV_ASPECT_RATIO, 1);

        overscan_multiplier.init (
            1 - (overscan.left + overscan.right) / width,
            1 - (overscan.top + overscan.bottom) / height
        );

        letterboxing = letterboxing.multiply (overscan_multiplier);

        coords = coords.scale (2);
        coords = coords.subtract (Graphene.Vec2.one ());
        coords = coords.multiply (letterboxing);

        vec.init (
            1 + coords.get_y () * coords.get_y () * WARP_X,
            1 + coords.get_x () * coords.get_x () * WARP_Y
        );
        coords = coords.multiply (vec);

        coords = coords.divide (letterboxing);
        coords = coords.add (Graphene.Vec2.one ());
        coords = coords.scale (0.5f);

        out_x = coords.get_x ();
        out_y = coords.get_y ();

        return true;
    }
}
