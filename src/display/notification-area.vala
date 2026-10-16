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
        var inner_revealer = new SpringRevealer () {
            child = popup,
            transition_type = SLIDE_LEFT,
            transition_damping = 0.75,
            transition_stiffness = 500,
            halign = END,
        };

        bool first = n_popups == 0;

        var outer_revealer = new Revealer () {
            child = inner_revealer,
            transition_type = SLIDE_UP,
            // First popup should appear immediately, but disappear with animation
            transition_duration = first ? 0 : 200,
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
                if (first)
                    outer_revealer.transition_duration = 200;

                update_transition (inner_revealer, false);
                inner_revealer.reveal_child = true;
            }
        });

        popup.dismissed.connect (() => {
            update_transition (inner_revealer, true);
            inner_revealer.reveal_child = false;
        });

        box.append (outer_revealer);

        n_popups++;
        update_empty ();
        outer_revealer.reveal_child = true;

        popup.start ();
    }

    private void update_empty () {
        can_focus = n_popups > 0;
        can_target = n_popups > 0;
    }

    private void update_transition (SpringRevealer revealer, bool hiding) {
        if (WidgetUtils.get_reduce_motion (revealer)) {
            revealer.transition_type = CROSSFADE;
            revealer.transition_damping = 1;
        } else {
            revealer.transition_type = SLIDE_LEFT;
            revealer.transition_damping = 0.75;
        }

        revealer.transition_clamp = hiding;
    }
}
