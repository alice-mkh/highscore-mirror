// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.RumbleIndicator : Adw.Bin {
    private const double SMOOTHING = 0.5;

    private Runner _runner;
    public Runner runner {
        get { return _runner; }
        set {
            if (runner != null) {
                runner.weak_unref (runner_weak_notify_cb);

                runner.notify["n-rumble-indicators"].disconnect (update_n_indicators);
                runner.redraw.disconnect (redraw_cb);
            }

            _runner = value;

            if (runner != null) {
                runner.weak_ref (runner_weak_notify_cb);

                runner.notify["n-rumble-indicators"].connect (update_n_indicators);
                runner.redraw.connect (redraw_cb);
            }

            update_n_indicators ();
        }
    }

    private Gtk.Box box;
    private Gtk.Image[] indicators;

    construct {
        can_focus = false;
        can_target = false;
        visible = false;

        box = new Gtk.Box (VERTICAL, 32);
        child = box;

        indicators = {};
    }

    static construct {
        set_css_name ("rumble-indicator");
    }

    private void runner_weak_notify_cb () {
        _runner = null;
        notify_property ("runner");

        update_n_indicators ();
    }

    private void update_n_indicators () {
        foreach (var indicator in indicators)
            box.remove (indicator);

        indicators = {};

        if (runner == null) {
            visible = false;
            return;
        }

        for (int i = 0; i < runner.n_rumble_indicators; i++) {
            var indicator = new Gtk.Image.from_icon_name (
                "gamepad-rumble-symbolic"
            );

            indicator.opacity = 0;

            box.prepend (indicator);
            indicators += indicator;
        }

        visible = runner.n_rumble_indicators > 0;

        redraw_cb ();
    }

    private void redraw_cb () {
        if (runner == null)
            return;

        for (int i = 0; i < runner.n_rumble_indicators; i++) {
            double strong_mag, weak_mag;
            runner.get_rumble_indicator (i, out strong_mag, out weak_mag);

            double prev_level = indicators[i].opacity;
            double level = (strong_mag + weak_mag) / 2;

            indicators[i].opacity = Adw.lerp (prev_level, level, SMOOTHING);
        }
    }
}
