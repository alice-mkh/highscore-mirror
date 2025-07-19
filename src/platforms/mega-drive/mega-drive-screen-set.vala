// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaDrive.ScreenSet : Highscore.ScreenSet {
    public override ScreenType get_screen_type (Hs.Region region) {
        var metadata = game.metadata as Metadata;

        if (metadata.requires_32x)
            return new CRTScreenType (region, MEGA_DRIVE_32X);

        return new CRTScreenType (region, MEGA_DRIVE);
    }
}
