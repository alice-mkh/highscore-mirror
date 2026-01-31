// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameView : Adw.Bin {
    private const int CURSOR_HIDE_TIMEOUT = 1000;

    public Game game { get; construct; }
    public bool secondary { get; construct; }

    public bool uses_pointer { get; private set; }

    public int top_inset { get; set; }
    public int bottom_inset { get; set; }
    public int left_inset { get; set; }
    public int right_inset { get; set; }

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

                runner.disconnect (redraw_id);
                redraw_id = 0;

                runner.notify["touch-overlay-name"].disconnect (recreate_touch_overlay);
                runner.notify["touch-player"].disconnect (recreate_touch_overlay);
                runner.notify["loading"].disconnect (recreate_touch_overlay);
                runner.controls_enabled_changed.disconnect (controls_enabled_changed_cb);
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

                runner.notify["touch-overlay-name"].connect (recreate_touch_overlay);
                runner.notify["touch-player"].connect (recreate_touch_overlay);
                runner.notify["loading"].connect (recreate_touch_overlay);
                runner.controls_enabled_changed.connect (controls_enabled_changed_cb);

                redraw_id = runner.redraw.connect (() => {
                    if (will_clear_snapshot) {
                        set_screen_set (runner.screen_set);
                        will_clear_snapshot = false;
                    }
                });

                set_screen_set (runner.screen_set);
            }

            display.runner = runner;
        }
    }

    private Gtk.Stack stack;
    private Gtk.Overlay overlay;
    private GLDisplay display;
    private OverlayView? touch_overlay;
    private PlaceholderPage placeholder;

    private ulong uses_pointer_id;
    private ulong redraw_id;

    private Gtk.EventControllerMotion? motion_controller;
    private int? active_screen_id;
    private Runner.CursorType current_cursor;

    private uint cursor_timeout_id;

    private Gdk.EventSequence? first_sequence;
    private bool has_sequence;
    private bool pointer_pressed;

    private Snapshot? previewed_snapshot;

    private ScreenSet? screen_set;
    private bool will_clear_snapshot;

    public GameView (Game game, bool secondary) {
        Object (game: game, secondary: secondary);
    }

    construct {
        focusable = true;

        overflow = HIDDEN;

        display = new GLDisplay (game, secondary);

        var offload = new Gtk.GraphicsOffload (display);
        // FIXME: offload.black_background = true; once vapi updates
        offload.@set ("black-background", true, null);

        overlay = new Gtk.Overlay ();
        overlay.child = offload;

        stack = new Gtk.Stack () {
            hhomogeneous = false,
            vhomogeneous = false,
        };

        stack.add_named (overlay, "game");

        placeholder = new PlaceholderPage ();
        bind_property ("top-inset",    placeholder, "margin-top",    SYNC_CREATE);
        bind_property ("bottom-inset", placeholder, "margin-bottom", SYNC_CREATE);
        stack.add_named (placeholder, "placeholder");

        var indicator = new RumbleIndicator () {
            valign = END,
            halign = END,
        };

        bind_property ("runner",       indicator, "runner",        SYNC_CREATE);
        bind_property ("bottom-inset", indicator, "margin-bottom", SYNC_CREATE);
        overlay.add_overlay (indicator);

        child = stack;

        var controller = new Gtk.EventControllerKey ();
        controller.key_pressed.connect ((keyval, keycode, state) => {
            if (runner == null || screen_set.has_placeholder)
                return Gdk.EVENT_PROPAGATE;

            var key = Keyboard.Key.from_keycode (keycode - 8);
            if (key == null)
                return Gdk.EVENT_PROPAGATE;

            return runner.key_pressed (key);
        });
        controller.key_released.connect ((keyval, keycode, state) => {
            if (runner == null)
                return;

            var key = Keyboard.Key.from_keycode (keycode - 8);
            if (key == null)
                return;

            runner.key_released (key);
        });
        add_controller (controller);

        var focus_controller = new Gtk.EventControllerFocus ();
        focus_controller.leave.connect (() => {
            if (runner == null || screen_set.has_placeholder)
                return;

            runner.focus_leave ();
        });
        add_controller (focus_controller);

        motion_controller = new Gtk.EventControllerMotion ();
        motion_controller.enter.connect ((x, y) => {
            if (uses_pointer && active_screen_id == null) {
                var screen = display.find_screen (x, y);
                if (screen != null)
                    update_cursor (runner.get_cursor (screen));
                else
                    update_cursor (DEFAULT);
            }

            if (current_cursor == DEFAULT)
                cursor_moved ();
        });
        motion_controller.motion.connect ((x, y) => {
            if (uses_pointer && active_screen_id == null) {
                var screen = display.find_screen (x, y);
                if (screen != null)
                    update_cursor (runner.get_cursor (screen));
                else
                    update_cursor (DEFAULT);
            }

            if (current_cursor == DEFAULT)
                cursor_moved ();
        });
        motion_controller.leave.connect (() => {
            if (uses_pointer && active_screen_id == null) {
                update_cursor (DEFAULT);
            }

            if (current_cursor == DEFAULT)
                display.cursor = null;
        });

        add_controller (motion_controller);

        var legacy_controller = new Gtk.EventControllerLegacy ();
        legacy_controller.event.connect (event => {
            if (runner == null || screen_set.has_placeholder)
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
        });
        add_controller (legacy_controller);

        notify["top-inset"].connect (update_insets);
        notify["left-inset"].connect (update_insets);
        notify["right-inset"].connect (update_insets);
        notify["bottom-inset"].connect (update_insets);

        update_insets ();
    }

    ~GameView () {
        if (cursor_timeout_id > 0)
            Source.remove (cursor_timeout_id);

        runner = null;
    }

    static construct {
        set_css_name ("game-view");
    }

    private inline int get_touch_player () {
        if (runner != null)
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

        var type = snapshot.get_controller_type (player);

        var controller_set = snapshot.platform.create_controller_set ();

        PlatformController? controller = null;

        if (type != null)
            controller = controller_set.get_controller (type);

        if (controller == null)
            controller = controller_set.get_controller (controller_set.default_controller);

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

        recreate_touch_overlay ();
        recreate_placeholder ();
    }

    private void recreate_touch_overlay () {
        string? overlay_name = null;

        if (screen_set == null)
            return;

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

        if (overlay_name == null) {
            update_insets ();
            return;
        }

        var register = OverlayRegister.get_instance ();
        var desc = register.get_overlay (overlay_name);

        if (desc == null)
            return;

        touch_overlay = new OverlayView (desc, touch_player);

        bind_property ("top-inset", touch_overlay, "margin-top", SYNC_CREATE);
        bind_property ("bottom-inset", touch_overlay, "margin-bottom", SYNC_CREATE);

        touch_overlay.notify["top-inset"].connect (update_insets);
        touch_overlay.notify["bottom-inset"].connect (update_insets);
        touch_overlay.notify["left-inset"].connect (update_insets);
        touch_overlay.notify["right-inset"].connect (update_insets);

        touch_overlay.button_pressed.connect (element => {
            if (runner != null)
                runner.touch_button_pressed (element);
        });

        touch_overlay.button_released.connect (element => {
            if (runner != null)
                runner.touch_button_released (element);
        });

        touch_overlay.stick_moved.connect ((element, x, y) => {
            if (runner != null)
                runner.touch_stick_moved (element, x, y);
        });

        touch_overlay.get_control_enabled.connect (control => {
            int player = get_touch_player ();
            if (player < 0)
                return false;

            if (previewed_snapshot != null) {
                var disabled_controls = previewed_snapshot.get_disabled_controls (player);

                return !(control in disabled_controls);
            }

            return runner.get_control_enabled (player, control);
        });

        touch_overlay.clear_touch_controls.connect (() => {
            if (runner != null)
                runner.clear_touch_controls ();
        });

        touch_overlay.rebuild ();

        overlay.add_overlay (touch_overlay);

        update_insets ();
    }

    private void recreate_placeholder () {
        placeholder.screen_set = screen_set;

        if (screen_set.has_placeholder && stack.visible_child == overlay) {
            stack.visible_child = placeholder;

            if (runner != null)
                runner.focus_leave ();

            focusable = false;
            grab_focus ();
        } else if (!screen_set.has_placeholder && stack.visible_child == placeholder) {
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
        display.runner = null;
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

        cursor_timeout_id = Timeout.add (CURSOR_HIDE_TIMEOUT, () => {
            display.cursor = new Gdk.Cursor.from_name ("none", null);
            cursor_timeout_id = 0;
            return Source.REMOVE;
        });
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

        display.show_snapshot (snapshot);

        set_screen_set (ScreenSet.create (DISPLAY, null, snapshot));

        if (touch_overlay != null)
            touch_overlay.refresh_enabled ();
    }

    public void clear_snapshot (bool now) {
        previewed_snapshot = null;

        display.clear_snapshot (now);

        if (now)
            set_screen_set (runner.screen_set);
        else
            will_clear_snapshot = true;

        if (touch_overlay != null)
            touch_overlay.refresh_enabled ();
    }

    public void clear () {
        display.clear ();
        set_screen_set (null);
    }

    public Gdk.Texture? get_raw_texture () {
        return display.get_raw_texture ();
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
}
