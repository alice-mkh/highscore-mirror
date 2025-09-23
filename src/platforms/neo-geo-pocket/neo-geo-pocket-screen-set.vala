// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.NeoGeoPocket.ScreenSet : Highscore.ScreenSet {
    public ScreenSet (Mode mode, Game game, Runner? runner, Snapshot? snapshot) {
        Object (mode: mode, game: game, runner: runner, snapshot: snapshot);
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/neo-geo-pocket/neo-geo-pocket.glsl";
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        var metadata = game.metadata as Metadata;

        shader.set_uniform_bool ("u_isColor", metadata.color);
    }

    public override VideoFilterPlatform get_filter_platform () {
        var metadata = game.metadata as Metadata;

        if (metadata.color)
            return NEO_GEO_POCKET_COLOR;

        return NEO_GEO_POCKET;
    }
}
