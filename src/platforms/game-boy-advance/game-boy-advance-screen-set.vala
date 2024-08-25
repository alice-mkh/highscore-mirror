// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoyAdvance.ScreenSet : Highscore.ScreenSet {
    public bool correct_colors { get; set; }

    private Settings settings;

    construct {
        settings = new GameSettings (game).get_platform ();

        notify["correct-colors"].connect (() => filter_changed ());

        settings.bind ("correct-colors", this, "correct-colors", GET);
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/game-boy-advance/game-boy-advance.glsl";
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        shader.set_uniform_bool ("u_correctColors", correct_colors);
    }
}
