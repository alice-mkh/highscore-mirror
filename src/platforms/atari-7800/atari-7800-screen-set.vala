// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Atari7800.ScreenSet : Highscore.ScreenSet {
    // NTSC: 1.219048, PAL: 1.223529
    private const double ASPECT_RATIO_THRESHOLD = 1.22;

    public override ScreenType get_screen_type (double aspect_ratio) {
        if (aspect_ratio > ASPECT_RATIO_THRESHOLD)
            return PAL;

        return NTSC_2PHASE;
    }
}
