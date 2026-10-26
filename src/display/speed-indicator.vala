// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SpeedIndicator : Adw.Bin {
    private const uint BLINK_DURATION = 1000;

    private Runner _runner;
    public Runner runner {
        get { return _runner; }
        set {
            if (runner != null) {
                runner.weak_unref (runner_weak_notify_cb);

                runner.notify["fast-forward"].disconnect (update_fast_forward);
                runner.notify["slow-motion"].disconnect (update_fast_forward);
            }

            _runner = value;

            if (runner != null) {
                runner.weak_ref (runner_weak_notify_cb);

                runner.notify["fast-forward"].connect (update_fast_forward);
                runner.notify["slow-motion"].connect (update_fast_forward);
            }
        }
    }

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
    }

    static construct {
        set_css_name ("speed-indicator");
    }

    private void runner_weak_notify_cb () {
        _runner = null;
        notify_property ("runner");
    }

    private void update_fast_forward () {
        if (runner == null) {
            visible = false;
            return;
        }

        if (runner.fast_forward)
            image.icon_name = "osd-fast-forward";
        else if (runner.slow_motion)
            image.icon_name = "osd-slow-motion";

        visible = runner.fast_forward || runner.slow_motion;

        if (visible) {
            animation.reset ();
            animation.play ();
        }
    }

    private void animation_cb (double value) {
        image.opacity = (value < 0.5) ? 1 : 0;
    }
}
