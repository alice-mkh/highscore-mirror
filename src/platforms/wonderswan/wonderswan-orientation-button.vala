// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.WonderSwan.OrientationButton : Adw.Bin {
    public bool portrait { get; set; }

    private Gtk.Button button;

    construct {
        button = new Gtk.Button () {
            icon_name = "wonderswan-portrait-symbolic",
        };

        button.add_css_class ("orientation");

        button.clicked.connect (() => {
            portrait = !portrait;
        });

        child = button;

        update_button ();

        notify["portrait"].connect (update_button);
    }

    private void update_button () {
        if (portrait) {
            button.add_css_class ("rotated");
            button.tooltip_text = _("Rotate to Landscape");
        } else {
            button.remove_css_class ("rotated");
            button.tooltip_text = _("Rotate to Portrait");
        }
    }
}
