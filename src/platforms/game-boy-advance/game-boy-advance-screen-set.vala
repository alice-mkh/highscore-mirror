// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoyAdvance.ScreenSet : Highscore.ScreenSet {
    public bool correct_colors { get; set; }
    public bool darken_colors { get; set; }

    private Settings settings;

    construct {
        settings = new GameSettings (game).get_platform ();

        notify["correct-colors"].connect (() => filter_changed ());
        notify["darken-colors"].connect (() => filter_changed ());

        settings.bind ("correct-colors", this, "correct-colors", GET);
        settings.bind ("darken-colors", this, "darken-colors", GET);
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/game-boy-advance/game-boy-advance.glsl";
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        shader.set_uniform_bool ("u_correctColors", correct_colors);
        shader.set_uniform_bool ("u_darkenColors", darken_colors);
    }
}
