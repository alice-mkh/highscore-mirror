// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SpeedIndicator : Adw.Bin {
    private const uint BLINK_DURATION = 1000;

    private Runner _runner;
    public Runner runner {
        get { return _runner; }
        set {
            if (runner != null) {
                runner.weak_unref (runner_weak_notify_cb);

                runner.notify["fast-forward"].disconnect (update);
                runner.notify["slow-motion"].disconnect (update);
                runner.notify["paused"].disconnect (update);
                runner.notify["resuming"].disconnect (update);
            }

            _runner = value;

            if (runner != null) {
                runner.weak_ref (runner_weak_notify_cb);

                runner.notify["fast-forward"].connect (update);
                runner.notify["slow-motion"].connect (update);
                runner.notify["paused"].connect (update);
                runner.notify["resuming"].connect (update);
            }
        }
    }

    public bool show_indicator { get; set; }

    private Gtk.Image image;
    private Adw.TimedAnimation animation;

    construct {
        can_focus = false;
        can_target = false;
        visible = false;

        image = new Gtk.Image ();
        child = image;

        animation = new Adw.TimedAnimation (
            this, 0, 1, BLINK_DURATION,
            new Adw.CallbackAnimationTarget (animation_cb)
        );

        animation.easing = LINEAR;
        animation.repeat_count = 0;

        notify["show-indicator"].connect (update);
    }

    static construct {
        set_css_name ("speed-indicator");
    }

    private void runner_weak_notify_cb () {
        _runner = null;
        notify_property ("runner");
    }

    private void update () {
        if (runner == null || !show_indicator) {
            visible = false;
            return;
        }

        bool paused = runner.paused && !runner.resuming;

        if (paused)
            image.icon_name = "osd-pause";
        if (runner.fast_forward)
            image.icon_name = "osd-fast-forward";
        else if (runner.slow_motion)
            image.icon_name = "osd-slow-motion";

        visible = paused || runner.fast_forward || runner.slow_motion;

        if (visible && !runner.paused) {
            animation.reset ();
            animation.play ();
        } else {
            image.opacity = 1;
        }
    }

    private void animation_cb (double value) {
        image.opacity = (value < 0.5) ? 1 : 0;
    }
}
