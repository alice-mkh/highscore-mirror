// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PcEngine.ScreenSet : Highscore.ScreenSet {
    public override ScreenType get_screen_type (double aspect_ratio) {
        return NTSC_2PHASE; // No official PAL model
    }
}
