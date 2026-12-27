// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.NeoGeoPocket.ScreenSet : Highscore.ScreenSet {
    public ScreenSet (Mode mode) {
        Object (mode: mode);
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/neo-geo-pocket/neo-geo-pocket.glsl";
    }

    public override VideoFilterPlatform get_filter_platform () {
        return NEO_GEO_POCKET;
    }
}
