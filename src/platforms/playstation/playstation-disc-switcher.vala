// This file is part of Highscore. License: GPL-3.0+.

[GtkTemplate (ui = "/app/drey/Highscore/platforms/playstation/playstation-disc-switcher.ui")]
public class Highscore.PlayStation.DiscSwitcher : Adw.Bin {
    public string[] discs { get; construct; }
    public uint selected_disc { get; set; }

    [GtkChild]
    private unowned Gtk.MenuButton button;
    [GtkChild]
    private unowned Gtk.ListBox listbox;

    private Gtk.ListBoxRow[] rows;
    private Gtk.Image[] checks;

    public DiscSwitcher (string[] discs) {
        Object (discs: discs);
    }

    construct {
        rows = {};
        checks = {};

        for (uint i = 0; i < discs.length; i++) {
            var box = new Gtk.Box (HORIZONTAL, 6);

            var label = new Gtk.Label (discs[i]) {
                xalign = 0,
                ellipsize = END,
            };

            var check = new Gtk.Image.from_icon_name ("object-select-symbolic") {
                opacity = (i == selected_disc) ? 1 : 0,
            };

            box.append (label);
            box.append (check);

            var row = new Gtk.ListBoxRow () {
                child = box,
            };

            listbox.append (row);

            rows += row;
            checks += check;
        }

        notify["selected-disc"].connect (() => {
            for (uint i = 0; i < discs.length; i++)
                checks[i].opacity = (i == selected_disc) ? 1 : 0;
        });
    }

    [GtkCallback]
    private void row_activated_cb (Gtk.ListBoxRow row) {
        for (uint i = 0; i < discs.length; i++) {
            if (row == rows[i]) {
                selected_disc = i;
                return;
            }
        }
    }

    public void track_fullscreen (FullscreenView view) {
        view.track_menu_button (button);
    }
}
