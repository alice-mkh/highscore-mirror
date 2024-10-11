// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.NeoGeoPocket.ScreenSet : Highscore.ScreenSet {
    public override ScreenType get_screen_type (double aspect_ratio) {
        var metadata = game.metadata as Metadata;

        if (metadata.color)
            return LCD_RGB;

        // TODO dotmatrix for monochrome games
        return UNKNOWN;
    }
}
