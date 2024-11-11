// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SegaGenesis.ScreenSet : Highscore.ScreenSet {
    public override ScreenType get_screen_type (Hs.Region region) {
        if (region == PAL)
            return PAL;

        // We always want 2 phases, even for 256 mode
        return NTSC_2PHASE;
    }
}
