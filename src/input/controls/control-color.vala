// This file is part of Highscore. License: GPL-3.0-or-later

internal enum Highscore.ControlColor {
    DEFAULT,
    BLUE,
    GREEN,
    YELLOW,
    RED,
    MAGENTA,
    LIGHT_PURPLE,
    DARK_PURPLE;

    public Gdk.RGBA to_rgba (bool dark) {
        Gdk.RGBA ret = {};

        switch (this) {
            case DEFAULT:
                ret.parse (dark ? "#FFF" : "#000");
                break;
            case BLUE:
                ret.parse (dark ? "#62A0EA" : "#1C71D8");
                break;
            case GREEN:
                ret.parse (dark ? "#33D17A" : "#26A269");
                break;
            case YELLOW:
                ret.parse (dark ? "#DEBB24" : "#C18200");
                break;
            case RED:
                ret.parse (dark ? "#ED333B" : "#C01C28");
                break;
            case MAGENTA:
                // oklch(0.65 0.16 352), oklch(0.55 0.16 352)
                ret.parse (dark ? "#D56099" : "#B3417B");
                break;
            case LIGHT_PURPLE:
                // oklch(0.85 0.2 290), oklch(0.75 0.2 290)
                ret.parse (dark ? "#CCC3FF" : "#AE99FF");
                break;
            case DARK_PURPLE:
                // oklch(0.6 0.2 290), oklch(0.5 0.2 290)
                ret.parse (dark ? "#8362ED" : "#6741CA");
                break;
            default:
                assert_not_reached ();
        }

        return ret;
    }
}
