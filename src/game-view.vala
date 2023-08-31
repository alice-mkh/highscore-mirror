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

                runner.disconnect (rotation_id);
                rotation_id = 0;

                runner.disconnect (redraw_id);
                redraw_id = 0;

                rotate (0_DEG, false);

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

                rotate (runner.rotation, false);

                rotation_id = runner.rotated.connect (animate => {
                    rotate (runner.rotation, animate);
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

                if (runner.running) {
                    current_frame = {
                        texture,
                        width, height,
                        runner.get_aspect_ratio (),
                        runner.flipped,
                    };
                }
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

    private Adw.SpringAnimation rotate_animation;
    private float angle;

    private ulong redraw_id;
    private ulong rotation_id;
    private ulong uses_pointer_id;
    private ulong cursor_id;
    private Gtk.GestureDrag? drag_gesture;

    private Settings settings;

    public bool bilinear_filtering { get; set; }
    public bool interframe_blending { get; set; }

    construct {
        focusable = true;

        overflow = HIDDEN;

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

        rotate_animation = new Adw.SpringAnimation (
            this, 0, 0,
            new Adw.SpringParams (0.8, 1, 300),
            new Adw.CallbackAnimationTarget (value => {
                angle = (float) value;

                if (angle < 0)
                    angle += 360;

                if (angle > 360)
                    angle -= 360;

                queue_draw ();

                // FIXME: If the drag gesture is active, runner needs a notify
            })
        );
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

    private void rotate (Runner.Rotation rotation, bool animate) {
        double target_angle = rotation.get_angle ();

        if (target_angle - angle > 180)
            target_angle -= 360;
        else if (target_angle - angle < -180)
            target_angle += 360;

        if (!animate) {
            angle = (float) target_angle;
            queue_draw ();
            return;
        }

        rotate_animation.value_from = angle;
        rotate_animation.value_to = target_angle;
        rotate_animation.play ();
    }

    private Graphene.Rect get_game_rect_for_rotation (FrameInfo frame, bool rotated) {
        int widget_width = get_width () * scale_factor;
        int widget_height = get_height () * scale_factor;

        double widget_aspect_ratio = widget_width / (double) widget_height;

        Graphene.Rect rect = {};

        if (!rotated) {
            if (widget_aspect_ratio > frame.aspect_ratio) {
                rect.size.width = Math.ceilf (widget_height * (float) frame.aspect_ratio);
                rect.size.height = widget_height;
            } else {
                rect.size.height = Math.ceilf (widget_width / (float) frame.aspect_ratio);
                rect.size.width = widget_width;
            }
        } else {
            if (widget_aspect_ratio > 1 / frame.aspect_ratio) {
                rect.size.height = Math.ceilf (widget_height / (float) frame.aspect_ratio);
                rect.size.width = widget_height;
            } else {
                rect.size.width = Math.ceilf (widget_width * (float) frame.aspect_ratio);
                rect.size.height = widget_width;
            }
        }

        rect.origin.x = Math.floorf ((widget_width - rect.size.width) / 2);
        rect.origin.y = Math.floorf ((widget_height - rect.size.height) / 2);

        return rect;
    }

    private Graphene.Rect get_game_rect (FrameInfo frame) {
        double angle = Math.fmod (this.angle, 180);

        if (angle < 0)
            angle += 180;

        int lower = (int) Math.floor (angle / 90);
        int upper = (int) Math.ceil (angle / 90);

        if (lower == upper)
            return get_game_rect_for_rotation (frame, lower % 2 != 0);

        var rect = get_game_rect_for_rotation (frame, false);
        var rotated_rect = get_game_rect_for_rotation (frame, true);

        double factor = angle / 90 - lower;

        if (angle > 90)
            factor = 1 - factor;

        return rect.interpolate (rotated_rect, factor);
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

        snapshot.translate ({ widget_width / 2.0f, widget_height / 2.0f });
        snapshot.rotate (angle);
        snapshot.translate ({ -widget_width / 2.0f, -widget_height / 2.0f });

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

    private void transform_coords (double in_x, double in_y, out double out_x, out double out_y) {
        assert (current_frame != null);

        int widget_width = get_width () * scale_factor;
        int widget_height = get_height () * scale_factor;

        Graphene.Rect rect = get_game_rect (current_frame);

        var transform = new Gsk.Transform ();

        transform = transform.scale (1 / rect.size.width, 1 / rect.size.height);
        transform = transform.translate ({ -rect.origin.x, -rect.origin.y });

        transform = transform.translate ({ widget_width / 2.0f, widget_height / 2.0f });
        transform = transform.rotate (-angle);
        transform = transform.translate ({ -widget_width / 2.0f, -widget_height / 2.0f });

        transform = transform.scale (scale_factor, scale_factor);

        var point = transform.transform_point ({ (float) in_x, (float) in_y });

        out_x = point.x.clamp (0, 1);
        out_y = point.y.clamp (0, 1);
    }
}
