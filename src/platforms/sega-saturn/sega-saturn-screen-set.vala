// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SegaSaturn.ScreenSet : Highscore.ScreenSet {
    public override ScreenType get_screen_type (Hs.Region region) {
        if (region == PAL)
            return PAL_SEGA_SATURN;

        return NTSC_SEGA_SATURN;
    }
}
