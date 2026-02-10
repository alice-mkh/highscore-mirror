// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.StarredIndicator : Gtk.Widget {
    public bool revealed { get; set; }
    public bool high_visibility { get; set; }

    private Gtk.Image icon;

    private Adw.TimedAnimation animation;
    private bool hiding;

    construct {
        icon = new Gtk.Image.from_icon_name ("starred-symbolic");
        icon.set_child_visible (false);

        icon.set_parent (this);

        var target = new Adw.CallbackAnimationTarget (animate_cb);
        animation = new Adw.TimedAnimation (this, 0, 1, 150, target);

        animation.done.connect (() => {
            if (animation.value < 0.5)
                icon.set_child_visible (false);
        });

        notify["revealed"].connect (() => {
            if (revealed)
                icon.set_child_visible (true);

            animation.skip ();

            hiding = !revealed;
            animation.value_from = 0;
            animation.value_to = 1;

            if (hiding)
                animation.easing = EASE_IN;
            else
                animation.easing = EASE_OUT;

            animation.play ();
        });

        notify["high-visibility"].connect (() => {
            if (high_visibility)
                add_css_class ("high-visibility");
            else
                remove_css_class ("high-visibility");
        });
    }

    static construct {
        set_css_name ("starred-indicator");
    }

    protected override void dispose () {
        if (icon != null) {
            icon.unparent ();
            icon = null;
        }

        base.dispose ();
    }

    protected override void measure (
        Gtk.Orientation orientation,
        int for_size,
        out int minimum,
        out int natural,
        out int minimum_baseline,
        out int natural_baseline) {
        if (icon.should_layout ()) {
            icon.measure (
                orientation, for_size,
                out minimum, out natural,
                out minimum_baseline, out natural_baseline
            );

            return;
        }

        minimum = natural = 0;
        minimum_baseline = natural_baseline = -1;
    }

    protected override void size_allocate (int width, int height, int baseline) {
        var transform = new Gsk.Transform ();

        if (!WidgetUtils.get_reduce_motion (this)) {
            var direction = get_direction ();
            float angle_direction = (direction == LTR) ? -1 : 1;
            float angle = (float) Adw.lerp (45 * angle_direction, 0, animation.value);

            transform = transform.translate ({ width / 2.0f, height / 2.0f });
            transform = transform.rotate (angle);
            transform = transform.translate ({ -width / 2.0f, -height / 2.0f });
        }

        icon.allocate (width, height, baseline, transform);
    }

    private void animate_cb (double value) {
        if (hiding)
            icon.opacity = 1.0 - value;
        else
            icon.opacity = value;

        queue_allocate ();
    }
}
