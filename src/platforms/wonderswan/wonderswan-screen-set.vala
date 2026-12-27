// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.WonderSwan.ScreenSet : Highscore.ScreenSet {
    public Game game { get; construct; }
    public bool rotated { get; set; }

    private Settings platform_settings;

    public ScreenSet (Mode mode, Game game) {
        Object (mode: mode, game: game);
    }

    construct {
        notify["rotated"].connect (() => {
            if (rotated)
                layout = new SingleLayout (DEFAULT_SCREEN, 270_DEG);
            else
                layout = new SingleLayout (DEFAULT_SCREEN);

            layout_changed (true);
        });

        platform_settings = game.get_settings ().get_platform (WONDERSWAN);
        platform_settings.bind ("rotated", this, "rotated", GET);
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/wonderswan/wonderswan.glsl";
    }

    public override VideoFilterPlatform get_filter_platform () {
        return WONDERSWAN;
    }
}
