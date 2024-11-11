// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Nintendo64.ScreenSet : Highscore.ScreenSet {
    public override ScreenType get_screen_type (Hs.Region region) {
        if (region == PAL)
            return PAL;

        // Automatic detects 2 phases, which produces really poor results for N64
        return NTSC_3PHASE;
    }
}
