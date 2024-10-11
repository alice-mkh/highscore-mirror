// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MasterSystem.ScreenSet : Highscore.ScreenSet {
    // NTSC: 1.306122 - 1.523611, PAL: 1.584216 - 1.847917
    private const double ASPECT_RATIO_THRESHOLD = 1.55;

    public override ScreenType get_screen_type (double aspect_ratio) {
        if (aspect_ratio > ASPECT_RATIO_THRESHOLD)
            return PAL;

        return NTSC_2PHASE;
    }
}
