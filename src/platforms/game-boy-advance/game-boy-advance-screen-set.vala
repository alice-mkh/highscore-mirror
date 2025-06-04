// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoyAdvance.ScreenSet : Highscore.ScreenSet {
    public bool backlight { get; set; }
    public bool is_lcd_filter { get; set; }
    public bool color_correction { get; set; }

    private GameSettings game_settings;
    private Settings settings;

    construct {
        game_settings = new GameSettings (game);
        game_settings.bind_property ("is-lcd-filter", this, "is-lcd-filter", SYNC_CREATE);
        game_settings.bind_property ("color-correction", this, "color-correction", SYNC_CREATE);

        settings = game_settings.get_platform ();
        settings.bind ("backlight", this, "backlight", GET);

        notify["backlight"].connect (() => {
            filter_changed ();
            screen_type_changed ();
        });

        notify["is-lcd-filter"].connect (() => filter_changed ());
        notify["color-correction"].connect (() => filter_changed ());
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/game-boy-advance/game-boy-advance.glsl";
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        shader.set_uniform_bool ("u_correctColors", is_lcd_filter || color_correction);
        shader.set_uniform_bool ("u_backlight", backlight);
    }

    public override ScreenType get_screen_type (Hs.Region region) {
        if (backlight)
            return new LCDScreenType (GAME_BOY_ADVANCE_BACKLIT);

        return new LCDScreenType (GAME_BOY_ADVANCE);
    }
}
