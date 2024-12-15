// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.WonderSwan.ScreenSet : Highscore.ScreenSet {
    public bool rotated { get; set; }

    public string video_filter { get; set; }
    public bool is_accurate { get; private set; }

    private Settings settings;
    private Settings game_settings;

    construct {
        notify["rotated"].connect (() => {
            if (rotated)
                layout = new SingleLayout (DEFAULT_SCREEN, 270_DEG);
            else
                layout = new SingleLayout (DEFAULT_SCREEN);

            layout_changed (true);
        });

        notify["video-filter"].connect (() => {
            is_accurate = video_filter == "accurate";
        });

        notify["is-accurate"].connect (() => filter_changed ());

        settings = new Settings ("app.drey.Highscore");
        game_settings = new GameSettings (game).get_platform ();

        game_settings.bind ("rotated", this, "rotated", GET);

        settings.bind ("video-filter", this, "video-filter", GET);
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/wonderswan/wonderswan.glsl";
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        var metadata = game.metadata as Metadata;

        shader.set_uniform_bool (
            "u_monochromeColors",
            !metadata.color && mode != DISPLAY && is_accurate
        );
    }

    public override ScreenType get_screen_type (Hs.Region region) {
        var metadata = game.metadata as Metadata;

        if (metadata.color)
            return LCD_RGB;

        return WONDERSWAN;
    }
}
