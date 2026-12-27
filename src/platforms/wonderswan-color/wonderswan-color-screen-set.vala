// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.WonderSwanColor.ScreenSet : WonderSwan.ScreenSet {
    public ScreenSet (Mode mode, Game game) {
        Object (mode: mode, game: game);
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/wonderswan-color/wonderswan-color.glsl";
    }

    public override VideoFilterPlatform get_filter_platform () {
        return WONDERSWAN_COLOR;
    }
}
