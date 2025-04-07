// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Atari7800.ScreenSet : Highscore.ScreenSet {
    public override ScreenType get_screen_type (Hs.Region region) {
        if (region == PAL)
            return PAL_ATARI_7800;

        return NTSC_ATARI_7800;
    }
}
