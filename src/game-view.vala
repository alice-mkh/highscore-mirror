// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameView : Gtk.Widget {
    private unowned Runner _runner;
    public unowned Runner runner {
        get { return _runner; }
        set {
            if (runner != null) {
                runner.weak_unref (runner_weak_notify_cb);

                if (uses_pointer) {
                    disconnect_pointer ();
                    uses_pointer = false;
                }

                runner.disconnect (uses_pointer_id);
                uses_pointer_id = 0;

                runner.disconnect (redraw_id);
                redraw_id = 0;

                current_frame = null;
                last_frame = null;
            }

            _runner = value;

            if (runner != null) {
                runner.weak_ref (runner_weak_notify_cb);

                if (runner.uses_pointer) {
                    connect_pointer ();
                    uses_pointer = true;
                }

                uses_pointer_id = runner.notify["uses-pointer"].connect (() => {
                    if (runner.uses_pointer)
                        connect_pointer ();
                    else
                        disconnect_pointer ();

                    uses_pointer = runner.uses_pointer;
                });

                redraw_id = runner.redraw.connect (() => {
                    last_frame = current_frame;

                    var texture = runner.texture;
                    float width = 0, height = 0;

                    if (texture != null) {
                        width = texture.width * runner.get_texture_width_multiplier ();
                        height = texture.height * runner.get_texture_height_multiplier ();
                    }

                    current_frame = {
                        texture,
                        width, height,
                        runner.get_aspect_ratio (),
                        runner.flipped,
                    };

                    queue_draw ();
                });

                var texture = runner.texture;
                float width = 0, height = 0;

                if (texture != null) {
                    width = texture.width * runner.get_texture_width_multiplier ();
                    height = texture.height * runner.get_texture_height_multiplier ();
                }

                current_frame = {
                    texture,
                    width, height,
                    runner.get_aspect_ratio (),
                    runner.flipped,
                };
            }
        }
    }

    public bool uses_pointer { get; private set; }

    private struct FrameInfo {
        Gdk.Texture? texture;
        float width;
        float height;
        double aspect_ratio;
        bool flipped;
    }

    private FrameInfo? current_frame;
    private FrameInfo? last_frame;

    private ulong redraw_id;
    private ulong uses_pointer_id;
    private ulong cursor_id;
    private Gtk.GestureDrag? drag_gesture;

    private Settings settings;

    public bool bilinear_filtering { get; set; }
    public bool interframe_blending { get; set; }

    construct {
        focusable = true;

        var controller = new Gtk.EventControllerKey ();
        controller.key_pressed.connect ((keyval, keycode, state) => {
            if (runner == null)
                return Gdk.EVENT_PROPAGATE;

            return runner.key_pressed ((int) keycode - 8);
        });
        controller.key_released.connect ((keyval, keycode, state) => {
            if (runner == null)
                return;

            runner.key_released ((int) keycode - 8);
        });
        add_controller (controller);

        settings = new Settings ("org.gnome.World.Highscore2");

        settings.bind ("bilinear-filtering", this, "bilinear-filtering", GET);
        settings.bind ("interframe-blending", this, "interframe-blending", GET);

        notify["bilinear-filtering"].connect (queue_draw);
        notify["interframe-blending"].connect (queue_draw);
    }

    ~GameView () {
        if (runner != null)
            runner.weak_unref (runner_weak_notify_cb);
    }

    static construct {
        set_css_name ("game-view");
    }

    private void runner_weak_notify_cb () {
        _runner = null;
        notify_property ("runner");
    }

    private Gdk.Cursor? create_cursor () {
        switch (runner.cursor) {
            case DEFAULT:
                return null;
            case CROSSHAIR:
                return new Gdk.Cursor.from_name ("crosshair", null);
            default:
                assert_not_reached ();
        }
    }

    private void connect_pointer () {
        if (uses_pointer)
            return;

        cursor = create_cursor ();
        cursor_id = runner.notify["cursor"].connect (() => {
            cursor = create_cursor ();
        });

        drag_gesture = new Gtk.GestureDrag ();
        drag_gesture.drag_begin.connect ((x, y) => {
            transform_coords (x, y, out x, out y);

            if (runner.drag_begin (x, y))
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

            runner.drag_update (x, y);
        });
        drag_gesture.drag_end.connect ((x, y) => {
            double start_x, start_y;

            if (drag_gesture.get_start_point (out start_x, out start_y)) {
                x += start_x;
                y += start_y;
            }

            transform_coords (x, y, out x, out y);

            runner.drag_end (x, y);
        });
        add_controller (drag_gesture);
    }

    private void disconnect_pointer () {
        if (!uses_pointer)
            return;

        remove_controller (drag_gesture);
        drag_gesture = null;

        runner.disconnect (cursor_id);
        cursor_id = 0;
        cursor = null;
    }

    private Graphene.Rect get_game_rect (FrameInfo frame) {
        int widget_width = get_width () * scale_factor;
        int widget_height = get_height () * scale_factor;
        double widget_aspect_ratio = widget_width / (double) widget_height;

        Graphene.Rect rect = {};

        if (widget_aspect_ratio > frame.aspect_ratio) {
            rect.size.width = Math.ceilf (widget_height * (float) frame.aspect_ratio);
            rect.origin.x = Math.floorf ((widget_width - rect.size.width) / 2);
            rect.origin.y = 0;
            rect.size.height = widget_height;
        } else {
            rect.size.height = Math.ceilf (widget_width / (float) frame.aspect_ratio);
            rect.origin.x = 0;
            rect.origin.y = Math.floorf ((widget_height - rect.size.height) / 2);
            rect.size.width = widget_width;
        }

        return rect;
    }


    protected override void snapshot (Gtk.Snapshot snapshot) {
        if (current_frame == null)
            return;

        if (last_frame != null && interframe_blending) {
            snapshot.push_cross_fade (0.5);
            snapshot_frame (last_frame, snapshot);
            snapshot.pop ();
            snapshot_frame (current_frame, snapshot);
            snapshot.pop ();
        } else {
            snapshot_frame (current_frame, snapshot);
        }
    }

    private void snapshot_frame (FrameInfo frame, Gtk.Snapshot snapshot) {
        if (runner == null || frame.texture == null)
            return;

        int widget_width = get_width () * scale_factor;
        int widget_height = get_height () * scale_factor;

        Graphene.Rect rect = get_game_rect (frame);

        snapshot.save ();

        snapshot.scale (1.0f / scale_factor, 1.0f / scale_factor);

        if (frame.flipped) {
            snapshot.translate ({ 0, widget_height });
            snapshot.scale (1.0f, -1.0f);
        }

        if (!bilinear_filtering && (rect.size.width > frame.width || rect.size.height > frame.height)) {
            float lower_scale = float.max (1, Math.ceilf (float.min (
                widget_width / frame.width,
                widget_height / frame.height
            )));

            float upper_scale = float.max (1, 1 + Math.ceilf (float.min (
                widget_width / frame.width,
                widget_height / frame.height
            )));

            Graphene.Rect intermediate_rect = {};

            double upscale_amount_x = rect.size.width / (frame.width * lower_scale) - 1;
            double upscale_amount_y = rect.size.height / (frame.height * lower_scale) - 1;
            double downscale_amount_x = 1 - rect.size.width / (frame.width * upper_scale);
            double downscale_amount_y = 1 - rect.size.height / (frame.height * upper_scale);

            intermediate_rect.origin.x = 0;
            intermediate_rect.origin.y = 0;

            if (upscale_amount_x < downscale_amount_x)
                intermediate_rect.size.width = frame.width * lower_scale;
            else
                intermediate_rect.size.width = frame.width * upper_scale;

            if (upscale_amount_y < downscale_amount_y)
                intermediate_rect.size.height = frame.height * lower_scale;
            else
                intermediate_rect.size.height = frame.height * upper_scale;

            snapshot.translate ({ rect.origin.x, rect.origin.y });
            snapshot.scale (
                rect.size.width / intermediate_rect.size.width,
                rect.size.height / intermediate_rect.size.height
            );

            runner.snapshot_frame (snapshot, frame.texture, NEAREST, intermediate_rect);
        } else {
            runner.snapshot_frame (snapshot, frame.texture, TRILINEAR, rect);
        }

        snapshot.restore ();
    }

    private inline double inverse_lerp (double a, double b, double t) {
        return (t - a) / (b - a);
    }

    private void transform_coords (double in_x, double in_y, out double out_x, out double out_y) {
        assert (current_frame != null);

        Graphene.Rect rect = get_game_rect (current_frame);

        out_x = inverse_lerp (rect.origin.x, rect.origin.x + rect.size.width, in_x);
        out_y = inverse_lerp (rect.origin.y, rect.origin.y + rect.size.height, in_y);

        out_x = out_x.clamp (0, 1);
        out_y = out_y.clamp (0, 1);
    }
}
