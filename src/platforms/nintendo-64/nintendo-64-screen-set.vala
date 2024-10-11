// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Nintendo64.ScreenSet : Highscore.ScreenSet {
    // NTSC: 1.344538, PAL: 1.333333
    private const double ASPECT_RATIO_THRESHOLD = 1.34;

    public override ScreenType get_screen_type (double aspect_ratio) {
        if (aspect_ratio < ASPECT_RATIO_THRESHOLD)
            return PAL;

        return NTSC_3PHASE;
    }
}
