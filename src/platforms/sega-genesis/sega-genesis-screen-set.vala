// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SegaGenesis.ScreenSet : Highscore.ScreenSet {
    // NTSC: 1.306122, PAL: 1.478601
    private const double ASPECT_RATIO_THRESHOLD = 1.4;

    public override ScreenType get_screen_type (double aspect_ratio) {
        if (aspect_ratio > ASPECT_RATIO_THRESHOLD)
            return PAL;

        return NTSC_2PHASE;
    }
}
