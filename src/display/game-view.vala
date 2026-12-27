// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/display/game-view.ui")]
public class Highscore.GameView : Adw.Bin {
    public signal void toggle_fullscreen ();

    private const int CURSOR_HIDE_TIMEOUT = 1000;

    public Game game { get; construct; }
    public bool secondary { get; construct; }

    public bool uses_pointer { get; private set; }

    public int top_inset { get; set; }
    public int bottom_inset { get; set; }
    public int left_inset { get; set; }
    public int right_inset { get; set; }

    public bool initial_loading { get; set; }
    public bool fully_shown { get; set; }
    public bool snapshots_open { get; set; }

    private bool _blurred;
    public bool blurred {
        get { return _blurred; }
        set {
            if (blurred == value)
                return;

            _blurred = value;

            if (blurred)
                offload.enabled = DISABLED;
            else
                offload.enabled = ENABLED;
        }
    }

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

                runner.notify["uses-pointer"].disconnect (notify_uses_pointer_cb);
                runner.notify["touch-overlay-name"].disconnect (recreate_touch_overlay);
                runner.notify["touch-player"].disconnect (recreate_touch_overlay);
                runner.notify["loading"].disconnect (recreate_touch_overlay);
                runner.notify["fast-forward"].disconnect (notify_fast_forward_cb);
                runner.controls_enabled_changed.disconnect (controls_enabled_changed_cb);
                runner.loading_snapshot.disconnect (show_snapshot);
                runner.redraw.disconnect (redraw_cb);
                runner.dmabuf_changed.disconnect (dmabuf_changed_cb);

                if (SHOW_FPS in Debug.get_flags ())
                    runner.notify["performance"].disconnect (fps_cb);
            }

            _runner = value;

            placeholder.runner = runner;

            if (runner != null) {
                runner.weak_ref (runner_weak_notify_cb);

                if (runner.uses_pointer) {
                    connect_pointer ();
                    uses_pointer = true;
                }

                runner.notify["uses-pointer"].connect (notify_uses_pointer_cb);
                runner.notify["touch-overlay-name"].connect (recreate_touch_overlay);
                runner.notify["touch-player"].connect (recreate_touch_overlay);
                runner.notify["loading"].connect (recreate_touch_overlay);
                runner.notify["fast-forward"].connect (notify_fast_forward_cb);
                runner.controls_enabled_changed.connect (controls_enabled_changed_cb);
                runner.loading_snapshot.connect (show_snapshot);
                runner.redraw.connect (redraw_cb);
                runner.dmabuf_changed.connect (dmabuf_changed_cb);

                set_screen_set (runner.screen_set);

                display.set_dmabufs (runner.get_dmabufs ());
                display.feed_frames (runner.get_frames ());

                if (SHOW_FPS in Debug.get_flags ()) {
                    runner.notify["performance"].connect (fps_cb);
                    fps_cb ();
                }
            }
        }
    }

    private void dmabuf_changed_cb () {
        display.set_dmabufs (runner.get_dmabufs ());
    }

    private void notify_uses_pointer_cb () {
        if (runner.uses_pointer)
            connect_pointer ();
        else
            disconnect_pointer ();

        uses_pointer = runner.uses_pointer;
    }

    private void notify_fast_forward_cb () {
        display.fast_forward = runner.fast_forward;
    }

    private void redraw_cb () {
        display.feed_frames (runner.get_frames ());

        if (will_clear_snapshot) {
            display.resume_frame_history ();
            set_screen_set (runner.screen_set);
            will_clear_snapshot = false;
        }
    }

    [GtkChild]
    private unowned FastBlurBin blur_bin;
    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned Gtk.Overlay overlay;
    [GtkChild]
    private unowned Gtk.GraphicsOffload offload;
    [GtkChild]
    private unowned PlaceholderPage placeholder;
    [GtkChild]
    private unowned Gtk.Label fps_label;
    [GtkChild]
    private unowned SpeedIndicator speed_indicator;

    private GLDisplay display;
    private OverlayView? touch_overlay;

    private int? active_screen_id;
    private Runner.CursorType current_cursor;

    private uint cursor_timeout_id;

    private Gdk.EventSequence? first_sequence;
    private bool has_sequence;
    private bool pointer_pressed;

    private Snapshot? previewed_snapshot;

    private ScreenSet? screen_set;
    private bool will_clear_snapshot;

    private double last_pointer_x;
    private double last_pointer_y;

    private GameSettings settings;

    public GameView (Game game, bool secondary) {
        Object (game: game, secondary: secondary);
    }

    construct {
        settings = game.get_settings ();

        display = new GLDisplay (secondary, settings);

        settings.bind_property ("console-video-filter", display, "console-video-filter-name", SYNC_CREATE);
        settings.bind_property ("handheld-video-filter", display, "handheld-video-filter-name", SYNC_CREATE);
        settings.bind_property ("crop-overscan", display, "crop-overscan", SYNC_CREATE);
        settings.bind_property ("deinterlacing", display, "deinterlacing", SYNC_CREATE);
        settings.bind_property ("color-correction", display, "color-correction", SYNC_CREATE);
        settings.bind_property ("interframe-blending", display, "interframe-blending", SYNC_CREATE);
        settings.bind_property ("tv-signal", display, "tv-signal", SYNC_CREATE);
        settings.bind_property ("tv-comb-filter", display, "tv-comb-filter", SYNC_CREATE);
        settings.bind_property ("tv-brightness", display, "tv-brightness", SYNC_CREATE);
        settings.bind_property ("tv-contrast", display, "tv-contrast", SYNC_CREATE);
        settings.bind_property ("tv-sharpness", display, "tv-sharpness", SYNC_CREATE);
        settings.bind_property ("tv-saturation", display, "tv-saturation", SYNC_CREATE);
        settings.bind_property ("tv-tint", display, "tv-tint", SYNC_CREATE);
        settings.bind_property ("tv-noise", display, "tv-noise", SYNC_CREATE);
        settings.bind_property ("crt-mask", display, "crt-mask", SYNC_CREATE);
        settings.bind_property ("crt-line-weight", display, "crt-line-weight", SYNC_CREATE);
        settings.bind_property ("crt-blending", display, "crt-blending", SYNC_CREATE);

        bind_property ("initial-loading", display, "initial-loading", SYNC_CREATE);

        offload.child = display;

        display.invalidated.connect (blur_bin.invalidate);

        notify["top-inset"].connect (update_insets);
        notify["left-inset"].connect (update_insets);
        notify["right-inset"].connect (update_insets);
        notify["bottom-inset"].connect (update_insets);

        notify["initial-loading"].connect (update_speed_indicator);
        notify["fully-shown"].connect (update_speed_indicator);
        notify["blurred"].connect (update_speed_indicator);
        notify["snapshots-open"].connect (update_speed_indicator);

        update_insets ();
    }

    ~GameView () {
        if (cursor_timeout_id > 0)
            Source.remove (cursor_timeout_id);

        runner = null;
    }

    static construct {
        set_css_name ("game-view");

        typeof (RumbleIndicator).ensure ();
    }

    [GtkCallback]
    private bool key_pressed_cb (uint keyval, uint keycode) {
        if (unlikely (runner == null || screen_set.has_placeholder))
            return Gdk.EVENT_PROPAGATE;

        var key = Keyboard.Key.from_keycode (keycode - 8);
        if (unlikely (key == NONE))
            return Gdk.EVENT_PROPAGATE;

        return runner.key_pressed (key);
    }

    [GtkCallback]
    private void key_released_cb (uint keyval, uint keycode) {
        if (unlikely (runner == null))
            return;

        var key = Keyboard.Key.from_keycode (keycode - 8);
        if (unlikely (key == NONE))
            return;

        runner.key_released (key);
    }

    [GtkCallback]
    private void focus_leave_cb () {
        if (unlikely (runner == null || screen_set.has_placeholder))
            return;

        runner.focus_leave ();
    }

    private void pointer_moved (double x, double y) {
        display.motion (x, y);

        if (uses_pointer && active_screen_id == null) {
            var screen = display.find_screen (x, y);
            if (screen != null)
                update_cursor (runner.get_cursor (screen));
            else
                update_cursor (DEFAULT);
        }

        if (current_cursor == DEFAULT)
            cursor_moved ();
    }

    [GtkCallback]
    private void motion_enter_cb (double x, double y) {
        pointer_moved (x, y);
    }

    [GtkCallback]
    private void motion_cb (double x, double y) {
        if (x == last_pointer_x && y == last_pointer_y)
            return;

        last_pointer_x = x;
        last_pointer_y = y;

        pointer_moved (x, y);
    }

    [GtkCallback]
    private void motion_leave_cb () {
        display.motion_leave ();

        if (uses_pointer && active_screen_id == null)
            update_cursor (DEFAULT);

        if (current_cursor == DEFAULT)
            display.cursor = null;
    }

    [GtkCallback]
    private void click_pressed_cb (Gtk.GestureClick gesture, int n_press, double x, double y) {
        // Don't even try to handle double clicks if it will interfere with game input
        if (current_cursor != DEFAULT || touch_overlay != null)
            gesture.set_state (DENIED);
    }

    [GtkCallback]
    private void click_released_cb (Gtk.GestureClick gesture, int n_press, double x, double y) {
        if (n_press == 2) {
            toggle_fullscreen ();
            gesture.set_state (CLAIMED);
            gesture.reset ();
        }
    }

    [GtkCallback]
    private bool event_cb (Gdk.Event event) {
        if (unlikely (runner == null || screen_set.has_placeholder))
            return Gdk.EVENT_PROPAGATE;

        var type = event.get_event_type ();
        var sequence = event.get_event_sequence ();

        double x, y;

        if (event.get_position (out x, out y)) {
            var native = get_native ();

            double nx, ny;
            native.get_surface_transform (out nx, out ny);

            x -= nx;
            y -= ny;

            Graphene.Point point = {};
            var root = get_root () as Gtk.Widget;
            assert (root.compute_point (
                this,
                { (float) x, (float) y },
                out point
            ));

            x = point.x;
            y = point.y;
        }

        if (type == BUTTON_PRESS || type == TOUCH_BEGIN) {
            if (!has_sequence) {
                first_sequence = sequence;
                has_sequence = true;
            }

            if (type == BUTTON_PRESS)
                pointer_pressed = true;

            if (runner.uses_pointer && has_sequence && first_sequence == sequence) {
                double screen_x, screen_y;
                var screen = display.find_screen (x, y);

                if (screen != null) {
                    display.transform_coords (
                        screen.id, x, y, out screen_x, out screen_y
                    );

                    if (runner.drag_begin (screen.id, screen_x, screen_y)) {
                        active_screen_id = screen.id;
                        update_cursor (runner.get_cursor (screen));

                        return Gdk.EVENT_STOP;
                    }
                }
            }

            if (touch_overlay != null) {
                Graphene.Point point = {};
                assert (compute_point (
                    touch_overlay, { (float) x, (float) y }, out point
                ));
                touch_overlay.drag_begin (sequence, point.x, point.y);

                return Gdk.EVENT_STOP;
            }

            return Gdk.EVENT_PROPAGATE;
        }

        if (type == MOTION_NOTIFY || type == TOUCH_UPDATE) {
            if (has_sequence &&
                first_sequence == sequence &&
                active_screen_id != null) {
                double screen_x, screen_y;
                display.transform_coords (
                    active_screen_id, x, y, out screen_x, out screen_y
                );

                runner.drag_update (screen_x, screen_y);

                if (type == MOTION_NOTIFY)
                    return Gdk.EVENT_PROPAGATE;

                return Gdk.EVENT_STOP;
            }

            if ((type == TOUCH_UPDATE || pointer_pressed) && touch_overlay != null) {
                Graphene.Point point = {};
                assert (compute_point (
                    touch_overlay, { (float) x, (float) y }, out point
                ));
                touch_overlay.drag_update (sequence, point.x, point.y);

                if (type == MOTION_NOTIFY)
                    return Gdk.EVENT_PROPAGATE;

                return Gdk.EVENT_STOP;
            }

            return Gdk.EVENT_PROPAGATE;
        }

        if (type == BUTTON_RELEASE || type == TOUCH_END) {
            if (type == BUTTON_RELEASE)
                pointer_pressed = false;

            if (has_sequence && first_sequence == sequence) {
                if (active_screen_id != null) {
                    var screen = display.find_screen (x, y);

                    runner.drag_end ();

                    if (screen == null || screen.id != active_screen_id)
                        update_cursor (DEFAULT);

                    active_screen_id = null;
                    has_sequence = false;

                    return Gdk.EVENT_STOP;
                }

                has_sequence = false;
            }

            if (touch_overlay != null) {
                touch_overlay.drag_end (sequence);
                return Gdk.EVENT_STOP;
            }

            return Gdk.EVENT_PROPAGATE;
        }

        if (type == TOUCH_CANCEL || type == GRAB_BROKEN) {
            if (has_sequence && first_sequence == sequence) {
                if (active_screen_id != null) {
                    runner.drag_end ();
                    active_screen_id = null;
                    update_cursor (DEFAULT);
                    has_sequence = false;

                    return Gdk.EVENT_STOP;
                }

                has_sequence = false;
            }

            if (touch_overlay != null)
                touch_overlay.drag_end (sequence);

            return Gdk.EVENT_PROPAGATE;
        }

        return Gdk.EVENT_PROPAGATE;
    }

    private inline int get_touch_player () {
        if (likely (runner != null))
            return runner.touch_player;

        var controller_manager = InputDeviceManager.get_instance ();
        if (!controller_manager.touch_enabled)
            return -1;

        return controller_manager.find_touch_player ();
    }

    private string? get_snapshot_overlay_name (Snapshot snapshot) {
        int player = get_touch_player ();
        if (player < 0)
            return null;

        var id = snapshot.get_controller_id (player);
        var factory = snapshot.platform.create_controller_factory (game);

        Controller? controller = null;

        if (id != null)
            controller = factory.create_controller (id, runner, player);

        if (controller == null) {
            controller = factory.create_controller (
                factory.default_controller, runner, player
            );
        }

        return controller.touch_overlay_name;
    }

    private void set_screen_set (ScreenSet? new_screen_set) {
        if (screen_set != null) {
            screen_set.touch_overlay_changed.disconnect (recreate_touch_overlay);
            screen_set.notify["has-placeholder"].disconnect (recreate_placeholder);
        }

        screen_set = new_screen_set;

        if (screen_set != null) {
            screen_set.touch_overlay_changed.connect (recreate_touch_overlay);
            screen_set.notify["has-placeholder"].connect (recreate_placeholder);
        }

        display.set_screen_set (new_screen_set);

        recreate_touch_overlay ();
        recreate_placeholder ();
    }

    private void recreate_touch_overlay () {
        if (secondary || screen_set == null)
            return;

        string? overlay_name = null;

        if (previewed_snapshot != null) {
            overlay_name = get_snapshot_overlay_name (previewed_snapshot);
        } else {
            if (runner == null)
                return;

            overlay_name = runner.touch_overlay_name;
        }

        overlay_name = screen_set.get_effective_touch_overlay_name (overlay_name);

        int touch_player = get_touch_player ();

        if (touch_overlay != null &&
            touch_overlay.player == touch_player &&
            touch_overlay.desc.name == overlay_name) {
            return;
        }

        if (touch_overlay != null) {
            overlay.remove_overlay (touch_overlay);
            touch_overlay = null;
        }

        if (unlikely (overlay_name == null)) {
            update_insets ();
            return;
        }

        var registry = OverlayRegistry.get_instance ();
        var desc = registry.get_overlay (overlay_name);

        if (unlikely (desc == null))
            return;

        touch_overlay = new OverlayView (desc, touch_player);

        bind_property ("top-inset", touch_overlay, "margin-top", SYNC_CREATE);
        bind_property ("bottom-inset", touch_overlay, "margin-bottom", SYNC_CREATE);

        touch_overlay.notify["top-inset"].connect (update_insets);
        touch_overlay.notify["bottom-inset"].connect (update_insets);
        touch_overlay.notify["left-inset"].connect (update_insets);
        touch_overlay.notify["right-inset"].connect (update_insets);

        touch_overlay.button_pressed.connect (touch_button_pressed_cb);
        touch_overlay.button_released.connect (touch_button_released_cb);
        touch_overlay.stick_moved.connect (touch_stick_moved_cb);
        touch_overlay.get_control_enabled.connect (touch_get_control_enabled_cb);
        touch_overlay.clear_touch_controls.connect (clear_touch_controls_cb);

        touch_overlay.rebuild ();

        overlay.add_overlay (touch_overlay);

        update_insets ();
    }

    private void touch_button_pressed_cb (string element) {
        if (likely (runner != null))
            runner.touch_button_pressed (element);
    }

    private void touch_button_released_cb (string element) {
        if (likely (runner != null))
            runner.touch_button_released (element);
    }

    private void touch_stick_moved_cb (string element, double x, double y) {
        if (likely (runner != null))
            runner.touch_stick_moved (element, x, y);
    }

    private bool touch_get_control_enabled_cb (string control) {
        if (unlikely (runner == null))
            return false;

        int player = get_touch_player ();
        if (player < 0)
            return false;

        var parts = control.split (":", 2);

        return runner.get_control_enabled (player, parts[0]);
    }

    private void clear_touch_controls_cb () {
        if (likely (runner != null))
            runner.clear_touch_controls ();
    }

    private void recreate_placeholder () {
        placeholder.screen_set = screen_set;

        bool has_placeholder = screen_set != null && screen_set.has_placeholder;

        if (has_placeholder && stack.visible_child == overlay) {
            stack.visible_child = placeholder;

            if (runner != null)
                runner.focus_leave ();

            focusable = false;
            grab_focus ();
        } else if (!has_placeholder && stack.visible_child == placeholder) {
            stack.visible_child = overlay;

            focusable = true;
            grab_focus ();
        }
    }

    private void controls_enabled_changed_cb (uint player) {
        if (player != get_touch_player ())
            return;

        touch_overlay.refresh_enabled ();
    }

    private void update_insets () {
        if (touch_overlay != null) {
            display.top_inset    = top_inset +    (int) Math.ceil (touch_overlay.top_inset);
            display.left_inset   = left_inset +   (int) Math.ceil (touch_overlay.left_inset);
            display.right_inset  = right_inset +  (int) Math.ceil (touch_overlay.right_inset);
            display.bottom_inset = bottom_inset + (int) Math.ceil (touch_overlay.bottom_inset);
        } else {
            display.top_inset =    top_inset;
            display.left_inset =   left_inset;
            display.right_inset =  right_inset;
            display.bottom_inset = bottom_inset;
        }
    }

    private void runner_weak_notify_cb () {
        _runner = null;
        notify_property ("runner");
    }

    private void update_cursor (Runner.CursorType cursor) {
        if (current_cursor == cursor)
            return;

        current_cursor = cursor;

        switch (cursor) {
            case DEFAULT:
                display.cursor = null;
                break;
            case CROSSHAIR:
                display.cursor = new Gdk.Cursor.from_name ("crosshair", null);

                if (cursor_timeout_id > 0) {
                    Source.remove (cursor_timeout_id);
                    cursor_timeout_id = 0;
                }

                break;
            default:
                assert_not_reached ();
        }
    }

    private void cursor_moved () {
        if (current_cursor != DEFAULT)
            return;

        display.cursor = null;

        if (cursor_timeout_id > 0)
            Source.remove (cursor_timeout_id);

        cursor_timeout_id = Timeout.add_once (
            CURSOR_HIDE_TIMEOUT, cursor_timeout_cb
        );
    }

    private void cursor_timeout_cb () {
        display.cursor = new Gdk.Cursor.from_name ("none", null);
        cursor_timeout_id = 0;
    }

    private void connect_pointer () {
    }

    private void disconnect_pointer () {
        if (!uses_pointer)
            return;

        active_screen_id = null;
        update_cursor (DEFAULT);
    }

    public void show_snapshot (Snapshot snapshot) {
        previewed_snapshot = snapshot;

        display.pause_frame_history ();

        try {
            display.feed_frames ({ snapshot.get_frame () });
        } catch (Error e) {
            critical ("Failed to show snapshot: %s", e.message);
        }

        set_screen_set (snapshot.platform.create_screen_set (
            DISPLAY, snapshot.manager.game, null, snapshot
        ));

        if (touch_overlay != null)
            touch_overlay.refresh_enabled ();
    }

    public void clear_snapshot (bool now) {
        previewed_snapshot = null;

        if (now) {
            display.resume_frame_history ();

            set_screen_set (runner.screen_set);

            display.feed_frames (runner.get_frames ());
        } else {
            will_clear_snapshot = true;
        }

        if (touch_overlay != null)
            touch_overlay.refresh_enabled ();
    }

    public void clear () {
        display.clear ();
        set_screen_set (null);
    }

    public Gdk.Texture? get_raw_texture (int which) {
        return display.get_raw_texture (which);
    }

    public Gsk.RenderNode? take_screenshot (ScreenshotType type) {
        return display.take_screenshot (type);
    }

    protected override bool focus (Gtk.DirectionType direction) {
        return true;
    }

    protected override bool grab_focus () {
        if (stack.visible_child == placeholder)
            return placeholder.grab_focus ();

        return base.grab_focus ();
    }

    public Graphene.Rect? get_display_bounds () {
        return display.get_display_bounds ();
    }

    private void fps_cb () {
        if (runner == null || runner.performance == null) {
            fps_label.visible = false;
            return;
        }

        var info = runner.performance;

        fps_label.visible = true;

        if (info.target_fps < 0)
            fps_label.label = "%02.02f / ∞".printf (info.fps);
        else
            fps_label.label = "%02.02f / %02.02f".printf (info.fps, info.target_fps);
    }

    [GtkCallback]
    private void snapshot_blurred_cb (Gtk.Snapshot snapshot) {
        display.set_blurred (true);
        blur_bin.child.snapshot (snapshot);
        display.set_blurred (false);
    }

    private void update_speed_indicator () {
        if (speed_indicator == null)
            return;

        speed_indicator.show_indicator = !initial_loading &&
                                         fully_shown &&
                                         !blurred &&
                                         !snapshots_open;
    }
}
