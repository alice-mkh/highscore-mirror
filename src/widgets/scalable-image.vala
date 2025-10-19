// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.ScalableImage : Gtk.Widget {
    public Gdk.Texture? texture { get; set; }

    construct {
        notify["texture"].connect (queue_draw);
    }

    static construct {
        set_css_name ("scalable-image");
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        if (texture == null)
            return;

        int w = get_width ();
        int h = get_height ();

        snapshot.append_texture (texture, {{ 0, 0 }, { w, h }});
    }
}
