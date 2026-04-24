// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.ControlColor {
    DEFAULT,
    BLUE,
    GREEN,
    YELLOW,
    RED,
    LIGHT_PURPLE,
    DARK_PURPLE;

    private Gdk.RGBA get_base_rgba () {
        Gdk.RGBA ret = {};

        switch (this) {
            case DEFAULT:
                ret.parse ("#000");
                break;
            case BLUE:
                ret.parse ("#3584E4");
                break;
            case GREEN:
                ret.parse ("#33D17A");
                break;
            case YELLOW:
                ret.parse ("#F6D32D");
                break;
            case RED:
                ret.parse ("#E01B24");
                break;
            case LIGHT_PURPLE:
                // oklch(0.95 0.2 290), blue goes out of gamut
                ret.parse ("#e3deff");
                ret.blue = 1.377198f;
                break;
            case DARK_PURPLE:
                // oklch(0.4 0.2 290)
                ret.parse ("#4e1ca8");
                break;
            default:
                assert_not_reached ();
        }

        return ret;
    }

    public Gdk.RGBA to_rgba (bool dark) {
        var rgba = get_base_rgba ();

        return Adw.rgba_to_standalone (rgba, dark);
    }
}
