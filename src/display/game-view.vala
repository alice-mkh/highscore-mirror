// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameView : Gtk.Widget {
    private Runner _runner;
    public Runner runner {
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

                runner.disconnect (screen_layout_id);
                screen_layout_id = 0;

                runner.disconnect (redraw_id);
                redraw_id = 0;

                runner.disconnect (load_id);
                load_id = 0;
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

                if (secondary) {
                    set_screen_layout (runner.get_secondary_screen_layout () ?? new SingleLayout (0), false);

                    screen_layout_id = runner.secondary_screen_layout_changed.connect (animate => {
                        set_screen_layout (runner.get_secondary_screen_layout () ?? new SingleLayout (0), animate);
                    });
                } else {
                    set_screen_layout (runner.get_screen_layout (), false);

                    screen_layout_id = runner.screen_layout_changed.connect (animate => {
                        set_screen_layout (runner.get_screen_layout (), animate);
                    });
                }

                redraw_id = runner.redraw.connect (() => {
                    last_frame = current_frame;

                    var texture = runner.texture;
                    float width = 0, height = 0;

                    if (texture != null) {
                        width = texture.width;
                        height = texture.height;
                    }

                    current_frame = {
                        texture,
                        width, height,
                        runner.get_aspect_ratio (),
                        runner.flipped,
                    };

                    screens = runner.get_screens ();

                    queue_draw ();
                });

                load_id = runner.loading_snapshot.connect (snapshot => {
                    show_snapshot (snapshot);
                });

                var texture = runner.texture;
                float width = 0, height = 0;

                if (texture != null) {
                    width = texture.width;
                    height = texture.height;
                }

                if (runner.running) {
                    current_frame = {
                        texture,
                        width, height,
                        runner.get_aspect_ratio (),
                        runner.flipped,
                    };
                }

                screens = runner.get_screens ();
            }

            queue_draw ();
        }
    }

    public bool uses_pointer { get; private set; }

    public bool secondary { get; set; }

    private struct FrameInfo {
        Gdk.Texture? texture;
        float width;
        float height;
        double aspect_ratio;
        bool flipped;
    }

    private FrameInfo? current_frame;
    private FrameInfo? last_frame;
    private Screen[]? screens;

    private ScreenLayout screen_layout;
    private ScreenLayout? prev_screen_layout;
    private Adw.SpringAnimation screen_layout_animation;

    private ulong redraw_id;
    private ulong load_id;
    private ulong screen_layout_id;
    private ulong uses_pointer_id;

    private Gtk.EventControllerMotion? motion_controller;
    private Gtk.GestureDrag? drag_gesture;
    private int? active_screen_id;
    private Screen.CursorType current_cursor;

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

        screen_layout_animation = new Adw.SpringAnimation (
            this, 0, 1,
            new Adw.SpringParams (1, 1, 800),
            new Adw.CallbackAnimationTarget (value => {
                queue_draw ();

                // FIXME: If the drag gesture is active, runner needs a notify
            })
        );
        screen_layout_animation.epsilon /= 10;
        screen_layout_animation.done.connect (() => {
            prev_screen_layout = null;
        });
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

    private void update_cursor (Screen.CursorType cursor) {
        if (current_cursor == cursor)
            return;

        current_cursor = cursor;

        switch (cursor) {
            case DEFAULT:
                this.cursor = null;
                break;
            case CROSSHAIR:
                this.cursor = new Gdk.Cursor.from_name ("crosshair", null);
                break;
            default:
                assert_not_reached ();
        }
    }

    private void connect_pointer () {
        if (uses_pointer)
            return;

        motion_controller = new Gtk.EventControllerMotion ();
        motion_controller.enter.connect ((x, y) => {
            if (active_screen_id != null)
                return;

            var screen = find_screen (x, y);
            if (screen != null)
                update_cursor (screen.cursor);
            else
                update_cursor (DEFAULT);
        });
        motion_controller.motion.connect ((x, y) => {
            if (active_screen_id != null)
                return;

            var screen = find_screen (x, y);
            if (screen != null)
                update_cursor (screen.cursor);
            else
                update_cursor (DEFAULT);
        });
        motion_controller.leave.connect (() => {
            if (active_screen_id != null)
                return;

            update_cursor (DEFAULT);
        });

        add_controller (motion_controller);

        drag_gesture = new Gtk.GestureDrag ();
        drag_gesture.drag_begin.connect ((x, y) => {
            var screen = find_screen (x, y);

            if (screen == null) {
                drag_gesture.set_state (DENIED);
                return;
            }

            transform_coords (screen.id, x, y, out x, out y);

            if (runner.drag_begin (screen.id, x, y)) {
                active_screen_id = screen.id;
                drag_gesture.set_state (CLAIMED);
                update_cursor (screen.cursor);
            } else {
                drag_gesture.set_state (DENIED);
            }
        });
        drag_gesture.drag_update.connect ((x, y) => {
            if (active_screen_id == null)
                return;

            double start_x, start_y;

            if (drag_gesture.get_start_point (out start_x, out start_y)) {
                x += start_x;
                y += start_y;
            }

            transform_coords (active_screen_id, x, y, out x, out y);
            runner.drag_update (x, y);
        });
        drag_gesture.drag_end.connect ((x, y) => {
            if (active_screen_id == null)
                return;

            double start_x, start_y;

            if (drag_gesture.get_start_point (out start_x, out start_y)) {
                x += start_x;
                y += start_y;
            }

            var screen = find_screen (x, y);
            transform_coords (active_screen_id, x, y, out x, out y);

            runner.drag_end (x, y);

            if (screen == null || screen.id != active_screen_id)
                update_cursor (DEFAULT);
            active_screen_id = null;
        });
        drag_gesture.cancel.connect (() => {
            if (active_screen_id == null)
                return;

            runner.drag_end (-1, -1);
            active_screen_id = null;
            update_cursor (DEFAULT);
        });
        add_controller (drag_gesture);
    }

    private void disconnect_pointer () {
        if (!uses_pointer)
            return;

        remove_controller (motion_controller);
        motion_controller = null;

        remove_controller (drag_gesture);
        drag_gesture = null;

        active_screen_id = null;
        update_cursor (DEFAULT);
    }

    private void set_screen_layout (ScreenLayout layout, bool animate) {
        if (screen_layout_animation.state == PLAYING)
            screen_layout_animation.skip ();

        if (!animate) {
            screen_layout = layout;
            prev_screen_layout = null;
            queue_draw ();
            return;
        }

        prev_screen_layout = screen_layout;
        screen_layout = layout;

        screen_layout_animation.play ();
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
        if (frame.texture == null || screens == null)
            return;

        int widget_width = get_width () * scale_factor;
        int widget_height = get_height () * scale_factor;

        double[] opacities;
        var layout_result = ScreenLayout.interpolate (
            prev_screen_layout,
            screen_layout,
            screen_layout_animation.value,
            widget_width,
            widget_height,
            (float) frame.aspect_ratio,
            screens,
            out opacities
        );

        assert (screens.length == layout_result.length);

        snapshot.save ();

        snapshot.scale (1.0f / scale_factor, 1.0f / scale_factor);

        if (frame.flipped) {
            snapshot.translate ({ 0, widget_height });
            snapshot.scale (1.0f, -1.0f);
        }

        int[] indices = new int[screens.length];
        for (int i = 0; i < screens.length; i++)
            indices[i] = i;

        qsort_with_data<int> (indices, sizeof (int), (a, b) => {
            if (opacities[a] < opacities[b])
                return -1;
            if (opacities[a] > opacities[b])
                return 1;
            return 0;
        });

        for (int i = 0; i < screens.length; i++) {
            var screen = screens[indices[i]];
            var result = layout_result[indices[i]];
            double opacity = opacities[indices[i]];

            if (!result.visible)
                continue;

            var transform = new Gsk.Transform ();
            transform = transform.translate ({ widget_width / 2.0f, widget_height / 2.0f });
            transform = transform.rotate (result.angle);
            transform = transform.translate ({ -widget_width / 2.0f, -widget_height / 2.0f });
            transform = transform.transform (result.transform);

            Graphene.Rect rect = {{ 0, 0 }, { result.width, result.height }};

            var transformed_rect = transform.transform_bounds (rect);

            if (!transformed_rect.intersection ({{ 0, 0 }, { widget_width, widget_height }}, null))
                continue;

            snapshot.save ();
            snapshot.transform (transform);

            if (opacity < 1)
                snapshot.push_opacity (opacity);

            snapshot.append_color ({ 0, 0, 0, 1 }, rect);

            Graphene.Rect texture_rect = rect;

            snapshot.push_clip (rect);

            texture_rect.size.width /= screen.area.size.width;
            texture_rect.size.height /= screen.area.size.height;
            texture_rect.origin.x -= screen.area.origin.x * texture_rect.size.width;
            texture_rect.origin.y -= screen.area.origin.y * texture_rect.size.height;

            Gsk.ScalingFilter filter = TRILINEAR;

            if (!bilinear_filtering && (rect.size.width > frame.width || rect.size.height > frame.height))
                filter = NEAREST;

            var snapshot_func = screen.get_snapshot_func ();
            if (snapshot_func != null)
                snapshot_func (snapshot, frame.texture, filter, texture_rect);
            else
                snapshot.append_scaled_texture (frame.texture, filter, texture_rect);

            snapshot.pop ();

            if (opacity < 1)
                snapshot.pop ();

            snapshot.restore ();
        }

        snapshot.restore ();
    }

    private void transform_coords (int screen_id, double x, double y, out double out_x, out double out_y) {
        transform_coords_do (screen_id, x, y, null, out out_x, out out_y);
    }

    private Screen? find_screen (double x, double y) {
        if (screens == null)
            return null;

        Screen? ret;
        transform_coords_do (null, x, y, out ret, null, null);
        return ret;
    }

    private void transform_coords_do (
        int? screen_id,
        double in_x,
        double in_y,
        out Screen? out_screen,
        out double out_x,
        out double out_y
    ) {
        if (current_frame == null) {
            out_screen = null;
            out_x = -1;
            out_y = -1;
            return;
        }

        int widget_width = get_width () * scale_factor;
        int widget_height = get_height () * scale_factor;

        var layout_info = ScreenLayout.interpolate (
            prev_screen_layout,
            screen_layout,
            screen_layout_animation.value,
            widget_width,
            widget_height,
            (float) current_frame.aspect_ratio,
            screens,
            null
        );

        // Reverse direction since the last screen will end up drawn at the top
        for (int i = layout_info.length - 1; i >= 0; i--) {
            var transform = new Gsk.Transform ();

            if (screen_id != null && screen_id != screens[i].id)
                continue;

            transform = transform.scale (1 / layout_info[i].width, 1 / layout_info[i].height);
            transform = transform.transform (layout_info[i].transform.invert ());

            transform = transform.translate ({ widget_width / 2.0f, widget_height / 2.0f });
            transform = transform.rotate (-layout_info[i].angle);
            transform = transform.translate ({ -widget_width / 2.0f, -widget_height / 2.0f });

            transform = transform.scale (scale_factor, scale_factor);

            var point = transform.transform_point ({ (float) in_x, (float) in_y });

            if (screen_id == null && (point.x < 0 || point.x > 1 || point.y < 0 || point.y > 1))
                continue;

            out_screen = screens[i];
            out_x = point.x.clamp (0, 1);
            out_y = point.y.clamp (0, 1);
            return;
        }

        out_screen = null;
        out_x = -1;
        out_y = -1;
    }

    public void clear () {
        current_frame = null;
        last_frame = null;
        screens = null;

        queue_draw ();
    }

    public void show_snapshot (Snapshot snapshot) {
        try {
            var texture = snapshot.get_screenshot ();
            var metadata = snapshot.get_metadata ();

            double aspect_ratio = metadata.get_double (
                "Screenshot", "Aspect Ratio"
            );
            bool flipped = metadata.get_boolean (
                "Screenshot", "Flipped"
            );

            current_frame = {
                texture,
                texture.width,
                texture.height,
                aspect_ratio,
                flipped
            };

            last_frame = null;

            queue_draw ();
        } catch (Error e) {
            critical ("Failed to show snapshot: %s", e.message);
        }
    }
}
