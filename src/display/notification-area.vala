// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.NotificationArea : Adw.Bin {
    private Gtk.Box box;
    private uint n_popups;

    construct {
        box = new Gtk.Box (VERTICAL, 0);

        child = box;
    }

    static construct {
        set_css_name ("notification-area");
    }

    public void add (NotificationPopup popup) {
        var revealer = new Gtk.Revealer () {
            child = popup,
            transition_type = SLIDE_LEFT,
            transition_duration = 200,
            halign = END,
        };

        revealer.notify["child-revealed"].connect (() => {
            if (!revealer.child_revealed) {
                box.remove (revealer);
                n_popups--;

                update_empty ();
            }
        });

        popup.dismissed.connect (() => {
            revealer.reveal_child = false;
        });

        box.append (revealer);

        n_popups++;
        update_empty ();
        revealer.reveal_child = true;
        popup.start_timer ();
    }

    private void update_empty () {
        can_focus = n_popups > 0;
        can_target = n_popups > 0;
    }
}
