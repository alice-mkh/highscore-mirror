// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameGear.ScreenSet : Highscore.ScreenSet {
    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/game-gear/game-gear.glsl";
    }

    public override ScreenType get_screen_type (Hs.Region region) {
        return new LCDScreenType (GAME_GEAR);
    }
}
