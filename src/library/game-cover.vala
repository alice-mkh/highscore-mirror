// This file is part of Highscore. License: GPL-3.0+.

private class Highscore.GameCover : Gtk.Widget {
    public Game game { get; set; }
    public bool width_for_height { get; set; }

    private Gtk.Image image;

    construct {
        overflow = HIDDEN;

        image = new Gtk.Image () {
            halign = CENTER,
            valign = CENTER,
        };
        image.add_css_class ("empty");
        image.set_parent (this);

        notify["game"].connect (() => {
            if (game != null)
                image.icon_name = game.platform.icon_name;
        });
/*
        image = new SnapshotThumbnail ();
        image.set_parent (this);

        notify["game"].connect (() => {
            var thumb = image as SnapshotThumbnail;

            if (game != null)
                thumb.snapshot = new Snapshot (game);
            else
                thumb.snapshot = null;
        });
*/
        notify["width-for-height"].connect (queue_resize);
    }

    static construct {
        set_css_name ("game-cover");
    }

    protected override void dispose () {
        if (image != null) {
            image.unparent ();
            image = null;
        }

        base.dispose ();
    }

    protected override Gtk.SizeRequestMode get_request_mode () {
        if (width_for_height)
            return WIDTH_FOR_HEIGHT;
        else
            return HEIGHT_FOR_WIDTH;
    }

    protected override void measure (
        Gtk.Orientation orientation,
        int for_size,
        out int minimum,
        out int natural,
        out int minimum_baseline,
        out int natural_baseline
    ) {
        image.measure (orientation, for_size, out minimum, null, null, null);

        minimum = int.max (minimum, 64);

        if ((orientation == HORIZONTAL) == width_for_height)
            natural = for_size >= 0 ? for_size : 64;
        else
            natural = int.min (minimum, 64);

        minimum_baseline = natural_baseline = -1;
    }

    protected override void size_allocate (int width, int height, int baseline) {
        image.allocate (width, height, baseline, null);
    }
}
