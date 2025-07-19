// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Nintendo64.ScreenSet : Highscore.ScreenSet {
    public override ScreenType get_screen_type (Hs.Region region) {
        return new CRTScreenType (region, NINTENDO_64);
    }
}
