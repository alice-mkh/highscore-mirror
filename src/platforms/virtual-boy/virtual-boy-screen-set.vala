// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.VirtualBoy.ScreenSet : Highscore.ScreenSet {
    public const int LEFT_ID = 0;
    public const int RIGHT_ID = 1;

    public StereoMode stereo_mode { get; set; }

    private Settings settings;

    construct {
        notify["stereo-mode"].connect (update_layout);

        update_layout ();

        settings = new Settings ("org.gnome.World.Highscore2.platforms.virtual-boy");

        settings.bind ("stereo-mode", this, "stereo-mode", GET);
    }

    private void update_layout () {
        if (stereo_mode == SIDE_BY_SIDE)
            layout = new HorizontalLayout ();
        else
            layout = new SingleLayout (LEFT_ID);

        layout_changed (false);
    }

    public override Screen[] get_screens () {
        var left_screen  = new Screen (LEFT_ID,  {{ 0, 0 }, { 1, 1 }});
        var right_screen = new Screen (RIGHT_ID, {{ 0, 0 }, { 1, 1 }});

        return ({ left_screen, right_screen });
    }
}
