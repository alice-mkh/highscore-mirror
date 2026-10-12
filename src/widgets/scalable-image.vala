// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.ScalableImage : Gtk.Widget {
    public Gdk.Texture? texture { get; set; }

    construct {
        notify["texture"].connect (queue_draw);
    }

    static construct {
        set_css_name ("scalable-image");
        set_accessible_role (IMG);
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        if (texture == null)
            return;

        texture.snapshot (snapshot, get_width (), get_height ());
    }
}
