// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MasterSystem.ScreenSet : Highscore.ScreenSet {
    public override ScreenType get_screen_type (Hs.Region region) {
        if (region == PAL)
            return PAL;

        // Automatic detects 3 phases because of overscan
        return NTSC_2PHASE;
    }
}
