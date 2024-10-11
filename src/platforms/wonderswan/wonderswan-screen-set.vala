// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.WonderSwan.ScreenSet : Highscore.ScreenSet {
    public bool rotated { get; set; }

    private Settings settings;

    construct {
        notify["rotated"].connect (() => {
            if (rotated)
                layout = new SingleLayout (DEFAULT_SCREEN, 270_DEG);
            else
                layout = new SingleLayout (DEFAULT_SCREEN);

            layout_changed (true);
        });

        settings = new GameSettings (game).get_platform ();

        settings.bind ("rotated", this, "rotated", GET);
    }

    public override ScreenType get_screen_type (double aspect_ratio) {
        var metadata = game.metadata as Metadata;

        if (metadata.color)
            return LCD_RGB;

        // TODO dotmatrix for monochrome games
        return UNKNOWN;
    }
}
