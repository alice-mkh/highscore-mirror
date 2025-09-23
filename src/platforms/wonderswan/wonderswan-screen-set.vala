// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.WonderSwan.ScreenSet : Highscore.ScreenSet {
    public bool rotated { get; set; }

    private Settings platform_settings;

    public ScreenSet (Mode mode, Game game, Runner? runner, Snapshot? snapshot) {
        Object (mode: mode, game: game, runner: runner, snapshot: snapshot);
    }

    construct {
        notify["rotated"].connect (() => {
            if (rotated)
                layout = new SingleLayout (DEFAULT_SCREEN, 270_DEG);
            else
                layout = new SingleLayout (DEFAULT_SCREEN);

            layout_changed (true);
        });

        platform_settings = new GameSettings (game).get_platform ("wonderswan");
        platform_settings.bind ("rotated", this, "rotated", GET);
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/wonderswan/wonderswan.glsl";
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        var metadata = game.metadata as Metadata;

        shader.set_uniform_bool ("u_isColor", metadata.color);
    }

    public override VideoFilterPlatform get_filter_platform () {
        var metadata = game.metadata as Metadata;

        if (metadata.color)
            return WONDERSWAN_COLOR;

        return WONDERSWAN;
    }
}
