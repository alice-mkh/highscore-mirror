// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SuperNes.ScreenSet : Highscore.ScreenSet {
    // NTSC: 1.306122, PAL: 1.584216
    private const double ASPECT_RATIO_THRESHOLD = 1.45;

    public override ScreenType get_screen_type (double aspect_ratio) {
        if (aspect_ratio > ASPECT_RATIO_THRESHOLD)
            return PAL;

        return NTSC_3PHASE;
    }
}
