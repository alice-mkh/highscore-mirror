// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.OverlayStick : OverlayControl {
    private const double RADIUS = 1.0 / 4.0;
    private const double DEADZONE = 0.05;

    private const double SNAP_DISTANCE = Math.PI / 24.0;

    private const float PERSPECTIVE_MULTIPLIER = 2;
    private const float TILT_ANGLE = 15;

    public signal void stick_moved (double x, double y);

    private enum State {
        IDLE,
        ACTIVE,
        SNAPPED;
    }

    private double drag_x;
    private double drag_y;

    private double initial_x;
    private double initial_y;

    private State last_state;
    private bool is_octagon;

    public OverlayStick (Rsvg.Handle handle, OverlayDescription.ControlData desc, string suffix) {
        Object (handle: handle, desc: desc, suffix: suffix);
    }

    construct {
        grab_on_press = true;

        is_octagon = desc.behavior == "octagon";

        add_css_class ("stick");
    }

    private State get_stick_coords (out double x, out double y) {
        x = (drag_x - initial_x);
        y = (drag_y - initial_y);

        double distance = Math.sqrt (x * x + y * y);

        if (distance < DEADZONE) {
            x = y = 0;
            return IDLE;
        }

        State state = ACTIVE;

        double angle = Math.atan2 (y, x);
        double max_distance;

        if (is_octagon) {
            if (angle < 0)
                angle += Math.PI * 2.0;

            // First, constrain the angle to the [0; π/4] range - the octagon
            // is symmetrical.
            double remainder = Math.fmod (angle, Math.PI / 4.0);

            // Snap the angle to the closest vertex
            if (distance >= RADIUS) {
                angle -= remainder;

                if (remainder < SNAP_DISTANCE) {
                    remainder = 0;
                    state = SNAPPED;
                }

                if (remainder > Math.PI / 4.0 - SNAP_DISTANCE) {
                    remainder = Math.PI / 4.0;
                    state = SNAPPED;
                }

                angle += remainder;
            }

            // Now constrain the stick to the octagon edges. This is a fairly
            // simple middle school geometry problem, but who ever remembers
            // that? Certainly not me, so I'll document it in way more detail
            // than needed.

            // Essentially we want to cast a beam from the octagon center at
            // our angle, and find the intersection with the octagon sides.

            // First, we need to adjust the angle. The angle is constrained to
            // the [0; π/4] range, and we have 2 vertices: at 0 and π/4 angles.
            // We want the farthest one. So - split our area in the middle and
            // use the second half, since everything is symmetrical.
            double a = double.max (remainder, Math.PI / 4.0 - remainder);

            // Our octagon is regular, so we can easily calculate its side
            // length (S) from its radius (R): that's just R×√(2-√2). And, the
            // distance distance from our intersection to that vertex is just
            // S×a/(π/4) (s).

            // Now, we form a triangle with the edges at:
            // - the center (C)
            // - the vertex at angle 0 (V)
            // - intersection of our beam and the octagon side (I)
            // We know the ∠C and ∠V; that would be `a` and 3π/8 (135°, split in
            // half) respectively. We also know the side opposite C - that's s,
            // and we need to find the side opposite V (d). So:
            // s / sin(a) = d / sin(3π/8)
            // d = s / sin(a) × sin(3π/8)
            // d = S × a/(π/4) / sin(a) × sin(3π/8)
            // d = R × √(2-√2) × a / (π/4) / sin(a) × sin(3π/8)
            // d = R × a / sin(a) × (√(2-√2) / (π/4) × sin(3π/8))
            // The √(2-√2) / (π/4) × sin(3π/8) part is constant, so we can
            // precompute it (as Vala can't do compile-time sin() and sqrt()).
            max_distance = RADIUS * a / Math.sin (a) * 0.900316316;
        } else {
            max_distance = RADIUS;
        }

        distance = (distance - DEADZONE) / (1 - DEADZONE);
        distance = distance.clamp (0.0, max_distance);

        x = Math.cos (angle) * distance;
        y = Math.sin (angle) * distance;

        return state;
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        int w = get_width ();
        int h = get_height ();
        float size = (w + h) / 2.0f;
        double scale = get_native ().get_surface ().scale;
        double x, y;

        get_stick_coords (out x, out y);

        snapshot.translate ({ w / 2.0f, h / 2.0f });
        snapshot.perspective (size * PERSPECTIVE_MULTIPLIER);
        snapshot.rotate_3d ((float) (x / RADIUS) * TILT_ANGLE, Graphene.Vec3.y_axis ());
        snapshot.rotate_3d ((float) (-y / RADIUS) * TILT_ANGLE, Graphene.Vec3.x_axis ());
        snapshot.translate ({ -w / 2.0f, -h / 2.0f });

        x = Math.round (w * x * scale) / scale;
        y = Math.round (h * y * scale) / scale;

        snapshot.translate ({ (float) x, (float) y });

        base.snapshot (snapshot);
    }

    public override void pressed (double x, double y) {
        initial_x = x;
        initial_y = y;
    }

    public override void moved (double x, double y) {
        drag_x = x;
        drag_y = y;

        notify_moved ();
    }

    public override void released () {
        drag_x = drag_y = initial_x = initial_y = 0;

        notify_moved ();
    }

    private void notify_moved () {
        double x, y;

        var state = get_stick_coords (out x, out y);

        stick_moved (x / RADIUS, y / RADIUS);
        queue_draw ();

        if (state != last_state) {
            if ((state == ACTIVE && last_state == IDLE) || state == SNAPPED)
                haptic_feedback.begin (true);
            else if (state == IDLE)
                haptic_feedback.begin (false);

            last_state = state;
        }
    }
}
