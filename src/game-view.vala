// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameView : Gtk.Widget {
    private Runner _runner;
    public Runner runner {
        get { return _runner; }
        set {
            if (runner != null) {
                disconnect_runner_delegate ();
                runner_delegate = null;
            }

            _runner = value;

            if (runner != null) {
                runner_delegate = RunnerDelegate.create (runner);
                connect_runner_delegate ();

                runner.redraw.connect (queue_draw);
            }
        }
    }

    public bool uses_pointer { get; private set; }

    private RunnerDelegate? runner_delegate;
    private ulong running_id;
    private ulong uses_pointer_id;
    private Binding? cursor_binding;
    private Gtk.GestureDrag? drag_gesture;

    public GameView () {
        focusable = true;

        var controller = new Gtk.EventControllerKey ();
        controller.key_pressed.connect ((keyval, keycode, state) => {
            if (runner == null)
                return Gdk.EVENT_PROPAGATE;

            int button = runner_delegate.map_key_to_button ((int) keycode - 8);

            if (button >= 0) {
                runner.core.button_pressed (1, button);
                return Gdk.EVENT_STOP;
            }

            return Gdk.EVENT_PROPAGATE;
        });
        controller.key_released.connect ((keyval, keycode, state) => {
            if (runner == null)
                return;

            int button = runner_delegate.map_key_to_button ((int) keycode - 8);

            if (button >= 0)
                runner.core.button_released (1, button);
        });
        add_controller (controller);
    }

    static construct {
        set_css_name ("core-view");
    }

    private void disconnect_runner_delegate () {
        if (uses_pointer) {
            disconnect_pointer ();
            uses_pointer = false;
        }

        runner.disconnect (running_id);
        running_id = 0;

        runner_delegate.disconnect (uses_pointer_id);
        uses_pointer_id = 0;
    }

    private void connect_runner_delegate () {
        running_id = runner.notify["running"].connect (() => {
            if (runner.running)
                runner_delegate.start ();
        });

        if (runner.running)
            runner_delegate.start ();

        if (runner_delegate.uses_pointer) {
            connect_pointer ();
            uses_pointer = true;
        }

        uses_pointer_id = runner_delegate.notify["uses-pointer"].connect (() => {
            if (runner_delegate.uses_pointer)
                connect_pointer ();
            else
                disconnect_pointer ();

            uses_pointer = runner_delegate.uses_pointer;
        });
    }

    private void connect_pointer () {
        if (uses_pointer)
            return;

        cursor_binding = runner_delegate.bind_property (
            "cursor", this, "cursor", SYNC_CREATE
        );

        drag_gesture = new Gtk.GestureDrag ();
        drag_gesture.drag_begin.connect ((x, y) => {
            transform_coords (x, y, out x, out y);

            if (runner_delegate.drag_begin (x, y))
                drag_gesture.set_state (CLAIMED);
            else
                drag_gesture.set_state (DENIED);
        });
        drag_gesture.drag_update.connect ((x, y) => {
            double start_x, start_y;

            if (drag_gesture.get_start_point (out start_x, out start_y)) {
                x += start_x;
                y += start_y;
            }

            transform_coords (x, y, out x, out y);

            runner_delegate.drag_update (x, y);
        });
        drag_gesture.drag_end.connect ((x, y) => {
            double start_x, start_y;

            if (drag_gesture.get_start_point (out start_x, out start_y)) {
                x += start_x;
                y += start_y;
            }

            transform_coords (x, y, out x, out y);

            runner_delegate.drag_end (x, y);
        });
        add_controller (drag_gesture);
    }

    private void disconnect_pointer () {
        if (!uses_pointer)
            return;

        remove_controller (drag_gesture);
        drag_gesture = null;

        cursor_binding.unbind ();
        cursor_binding = null;
        cursor = null;
    }

    private Graphene.Rect get_game_rect () {
        double aspect_ratio = runner.get_aspect_ratio ();

        int widget_width = get_width () * scale_factor;
        int widget_height = get_height () * scale_factor;
        double widget_aspect_ratio = widget_width / (double) widget_height;

        Graphene.Rect rect = {};

        if (widget_aspect_ratio > aspect_ratio) {
            rect.size.width = Math.ceilf (widget_height * (float) aspect_ratio);
            rect.origin.x = Math.floorf ((widget_width - rect.size.width) / 2);
            rect.origin.y = 0;
            rect.size.height = widget_height;
        } else {
            rect.size.height = Math.ceilf (widget_width / (float) aspect_ratio);
            rect.origin.x = 0;
            rect.origin.y = Math.floorf ((widget_height - rect.size.height) / 2);
            rect.size.width = widget_width;
        }

        return rect;
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        if (runner == null)
            return;

        var texture = runner.get_texture ();

        int widget_width = get_width () * scale_factor;
        int widget_height = get_height () * scale_factor;

        Graphene.Rect rect = get_game_rect ();

        snapshot.scale (1.0f / scale_factor, 1.0f / scale_factor);

        if (rect.size.width > texture.width || rect.size.height > texture.height) {
            float lower_scale = float.max (1, Math.ceilf (float.min (
                widget_width / texture.width,
                widget_height / texture.height
            )));

            float upper_scale = float.max (1, 1 + Math.ceilf (float.min (
                widget_width / texture.width,
                widget_height / texture.height
            )));

            Graphene.Rect intermediate_rect = {};

            double upscale_amount_x = rect.size.width / (texture.width * lower_scale) - 1;
            double upscale_amount_y = rect.size.height / (texture.height * lower_scale) - 1;
            double downscale_amount_x = 1 - rect.size.width / (texture.width * upper_scale);
            double downscale_amount_y = 1 - rect.size.height / (texture.height * upper_scale);

            intermediate_rect.origin.x = 0;
            intermediate_rect.origin.y = 0;

            if (upscale_amount_x < downscale_amount_x)
                intermediate_rect.size.width = texture.width * lower_scale;
            else
                intermediate_rect.size.width = texture.width * upper_scale;

            if (upscale_amount_y < downscale_amount_y)
                intermediate_rect.size.height = texture.height * lower_scale;
            else
                intermediate_rect.size.height = texture.height * upper_scale;

            snapshot.translate ({ rect.origin.x, rect.origin.y });
            snapshot.scale (
                rect.size.width / intermediate_rect.size.width,
                rect.size.height / intermediate_rect.size.height
            );
            snapshot.append_scaled_texture (texture, NEAREST, intermediate_rect);
        } else {
            snapshot.append_scaled_texture (texture, TRILINEAR, rect);
        }
    }

    private inline double inverse_lerp (double a, double b, double t) {
        return (t - a) / (b - a);
    }

    private void transform_coords (double in_x, double in_y, out double out_x, out double out_y) {
        Graphene.Rect rect = get_game_rect ();

        out_x = inverse_lerp (rect.origin.x, rect.origin.x + rect.size.width,  in_x);
        out_y = inverse_lerp (rect.origin.y, rect.origin.y + rect.size.height, in_y);

        out_x = out_x.clamp (0, 1);
        out_y = out_y.clamp (0, 1);
    }
}
