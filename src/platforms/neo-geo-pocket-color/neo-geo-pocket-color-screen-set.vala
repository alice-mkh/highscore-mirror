// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.NeoGeoPocketColor.ScreenSet : NeoGeoPocket.ScreenSet {
    public ScreenSet (Mode mode) {
        Object (mode: mode);
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/neo-geo-pocket-color/neo-geo-pocket-color.glsl";
    }

    public override VideoFilterPlatform get_filter_platform () {
        return NEO_GEO_POCKET_COLOR;
    }
}
