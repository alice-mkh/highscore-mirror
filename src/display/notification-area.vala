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
        var inner_revealer = new Gtk.Revealer () {
            child = popup,
            transition_type = SLIDE_LEFT,
            transition_duration = 200,
            halign = END,
        };

        var outer_revealer = new Gtk.Revealer () {
            child = inner_revealer,
            transition_type = SLIDE_UP,
            transition_duration = 200,
        };

        inner_revealer.notify["child-revealed"].connect (() => {
            if (!inner_revealer.child_revealed)
                outer_revealer.reveal_child = false;
        });

        outer_revealer.notify["child-revealed"].connect (() => {
            if (!outer_revealer.child_revealed) {
                box.remove (outer_revealer);
                n_popups--;

                update_empty ();
            } else {
                inner_revealer.reveal_child = true;
            }
        });

        popup.dismissed.connect (() => {
            inner_revealer.reveal_child = false;
        });

        box.append (outer_revealer);

        n_popups++;
        update_empty ();
        outer_revealer.reveal_child = true;
        popup.start_timer ();
    }

    private void update_empty () {
        can_focus = n_popups > 0;
        can_target = n_popups > 0;
    }
}
