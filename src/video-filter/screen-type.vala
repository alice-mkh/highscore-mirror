// This file is part of Highscore. License: GPL-3.0-or-later

public abstract class Highscore.ScreenType : Object {
    public abstract string get_filter (bool enable_crt);

    public virtual bool warp_pointer (
        bool enable_crt,
        float width,
        float height,
        float aspect_ratio,
        float x,
        float y,
        out float out_x,
        out float out_y
    ) {
        out_x = -1;
        out_y = -1;
        return false;
    }
}

public class Highscore.PlaceholderScreenType : ScreenType {
    public override string get_filter (bool enable_crt) {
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
        RGB,
        BGR,
        GAME_BOY_COLOR,
        GAME_BOY_ADVANCE,
        GAME_BOY_ADVANCE_BACKLIT,
        NEO_GEO_POCKET_COLOR,
        NINTENDO_DS;
    }

    public Variant variant { get; construct; }

    public LCDScreenType (Variant variant) {
        Object (variant: variant);
    }

    public override string get_filter (bool enable_crt) {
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
            case RGB:
                return "lcd-rgb";
            case BGR:
                return "lcd-bgr";
            case GAME_BOY_COLOR:
                return "lcd-game-boy-color";
            case GAME_BOY_ADVANCE:
                return "lcd-game-boy-advance";
            case GAME_BOY_ADVANCE_BACKLIT:
                return "lcd-game-boy-advance-backlit";
            case NEO_GEO_POCKET_COLOR:
                return "lcd-neo-geo-pocket-color";
            case NINTENDO_DS:
                return "lcd-nintendo-ds";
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
        SUPER_GAME_BOY,
        SEGA_8BIT,
        MEGA_DRIVE,
        SEGA_SATURN,
        OTHER,
    }

    public Hs.Region region { get; construct; }
    public Variant variant { get; construct; }

    public CRTScreenType (Hs.Region region, Variant variant) {
        Object (region: region, variant: variant);
    }

    public override string get_filter (bool enable_crt) {
        string composite, region_name;
        string? variant_name;

        switch (region) {
            case NTSC:
                region_name = "ntsc";
                break;
            case PAL:
                region_name = "pal";
                break;
            case UNKNOWN:
                region_name = "ntsc";
                break;
            default:
                assert_not_reached ();
        }

        switch (variant) {
            case ATARI_2600:
                variant_name = "atari-2600";
                break;
            case ATARI_7800:
                variant_name = "atari-7800";
                break;
            case NES:
                variant_name = "nes";
                break;
            case SUPER_NES:
                variant_name = "super-nes";
                break;
            case SUPER_GAME_BOY:
                variant_name = "super-game-boy";
                break;
            case SEGA_8BIT:
                variant_name = "sega-8bit";
                break;
            case MEGA_DRIVE:
                variant_name = "mega-drive";
                break;
            case SEGA_SATURN:
                variant_name = "sega-saturn";
                break;
            case OTHER:
                variant_name = null;
                break;
            default:
                assert_not_reached ();
        }

        if (variant_name != null)
            composite = @"$region_name-$variant_name";
        else
            composite = region_name;

        if (enable_crt)
            return @"interlace | $composite | crt-cyclon-ntsc";
        else
            return @"interlace | $composite | interlace-finalize | aann";
    }

    public override bool warp_pointer (
        bool enable_crt,
        float width,
        float height,
        float aspect_ratio,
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
        const float WARP_X = 0;
        const float WARP_Y = 0.02f;

        Graphene.Vec2 coords = {}, vec = {}, letterboxing = {};

        coords.init (x, y);

        if (aspect_ratio > TV_ASPECT_RATIO)
            letterboxing.init (1, TV_ASPECT_RATIO / aspect_ratio);
        else
            letterboxing.init (aspect_ratio / TV_ASPECT_RATIO, 1);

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
