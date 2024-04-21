// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadController : Adw.Bin {
    private const int REPEAT_DELAY = 200;
    private const int REPEAT_INTERVAL_SLOW = 250;
    private const int REPEAT_INTERVAL_FAST = 50;
    private const double ANALOG_DEADZONE = 0.3;

    public signal void navigate (InputDirection direction);
    public signal void select ();
    public signal void cancel ();

    public Gtk.Widget widget { get; construct; }
    public GamepadType? gamepad_type { get; private set; }
    public Gamepad? gamepad { get; private set; }

    public bool has_used { get; private set; }

    public string select_label { get; set; default = ""; }
    public string cancel_label { get; set; default = ""; }

    private ulong gamepad_type_id;

    private Settings settings;

    private uint repeat_delay_cb_id;
    private uint repeat_cb_id;

    private bool dpad_pressed[InputDirection.N_DIRECTIONS];

    private InputDirection? analog_direction;
    private double analog_distance;

    private bool input_enabled;

    public GamepadController (Gtk.Widget widget) {
        Object (widget: widget);
    }

    construct {
        GamepadManager.get_instance ().notify["main-gamepad"].connect (() => {
            update_main_gamepad ();
        });

        update_main_gamepad ();

        input_enabled = widget.get_mapped ();

        widget.map.connect (check_input_enabled);
        widget.unmap.connect (check_input_enabled);

        widget.realize.connect (realize_cb);
        widget.unrealize.connect (unrealize_cb);

        if (widget.get_realized ())
            realize_cb ();

        check_input_enabled ();
    }

    protected override void dispose () {
        if (settings != null) {
            settings.disconnect (gamepad_type_id);
            settings = null;
            gamepad_type_id = 0;
        }

        base.dispose ();
    }

    private void update_main_gamepad () {
        if (gamepad != null) {
            settings.disconnect (gamepad_type_id);
            settings = null;
            gamepad_type = null;
            gamepad_type_id = 0;

            gamepad.button_pressed.disconnect (button_pressed_cb);
            gamepad.button_released.disconnect (button_released_cb);
            gamepad.analog_moved.disconnect (analog_moved_cb);

            widget.remove_css_class ("gamepad-available");
        }

        gamepad = GamepadManager.get_instance ().main_gamepad;

        if (gamepad != null) {
            settings = gamepad.create_settings ();

            gamepad_type_id = settings.changed["type"].connect (() => {
                gamepad_type = GamepadType.from_id (settings.get_string ("type"), null);
            });

            gamepad_type = GamepadType.from_id (settings.get_string ("type"), null);

            gamepad.button_pressed.connect (button_pressed_cb);
            gamepad.button_released.connect (button_released_cb);
            gamepad.analog_moved.connect (analog_moved_cb);

            widget.add_css_class ("gamepad-available");
        }
    }

    private void button_pressed_cb (Gamepad.Button button) {
        if (!input_enabled)
            return;

        foreach (var dir in InputDirection.all ()) {
            if (button == dir.get_button ()) {
                if (dpad_pressed[dir])
                    return;

                navigate (dir);
                start_repeat_delay ();
                dpad_pressed[dir] = true;
                break;
            }
        }
    }

    private void button_released_cb (Gamepad.Button button) {
        if (!input_enabled)
            return;

        foreach (var dir in InputDirection.all ()) {
            if (button == dir.get_button ()) {
                if (!dpad_pressed[dir])
                    return;

                dpad_pressed[dir] = false;
                break;
            }
        }

        if (button == gamepad_type.select_button) {
            select ();
            return;
        }

        if (button == gamepad_type.cancel_button) {
            cancel ();
            return;
        }

        if (repeat_delay_cb_id > 0) {
            Source.remove (repeat_delay_cb_id);
            repeat_delay_cb_id = 0;
        }
    }

    private void analog_moved_cb (Gamepad.Analog analog, double x, double y) {
        if (!input_enabled)
            return;

        double distance = Math.sqrt (x * x + y * y);
        double angle = Math.atan2 (y, x);

        if (distance < ANALOG_DEADZONE) {
            analog_direction = null;
            analog_distance = 0;
            return;
        }

        foreach (var dir in InputDirection.all ()) {
            if (AnalogUtils.is_pointing_at_direction (angle, 0, dir)) {
                analog_direction = dir;
                break;
            }
        }

        // Normalize to [0-1]
        analog_distance = (distance - ANALOG_DEADZONE) / (1 - ANALOG_DEADZONE);

        start_repeat ();
    }

    private void start_repeat_delay () {
        if (repeat_cb_id > 0)
            return;

        if (repeat_delay_cb_id > 0)
            Source.remove (repeat_delay_cb_id);

        repeat_delay_cb_id = Timeout.add_once (REPEAT_DELAY, () => {
            repeat_delay_cb_id = 0;
            start_repeat ();
        });
    }

    private void start_repeat () {
        if (repeat_cb_id > 0)
            return;

        repeat_cb ();
    }

    private void repeat_cb () {
        int duration = REPEAT_INTERVAL_FAST;

        if (analog_direction != null) {
            navigate (analog_direction);

            double intensity = analog_distance.clamp (0, 1);

            duration = (int) Math.round (Adw.lerp (
                REPEAT_INTERVAL_SLOW, REPEAT_INTERVAL_FAST, intensity
            ));
        } else {
            int n_directions = 0;

            foreach (var dir in InputDirection.all ()) {
                if (dpad_pressed[dir] || dir == analog_direction) {
                    navigate (dir);
                    n_directions++;
                }
            }

            if (n_directions == 0) {
                repeat_cb_id = 0;
                return;
            }
        }

        repeat_cb_id = Timeout.add_once (duration, repeat_cb);
    }

    private void realize_cb () {
        var root = widget.root;

        if (root is Gtk.Window) {
            root.notify["is-active"].connect (check_input_enabled);
            root.notify["visible-dialog"].connect (check_input_enabled);
        }
    }

    private void unrealize_cb () {
        var root = widget.root;

        if (root is Gtk.Window) {
            root.notify["is-active"].disconnect (check_input_enabled);
            root.notify["visible-dialog"].disconnect (check_input_enabled);
        }
    }

    private void check_input_enabled () {
        bool mapped = widget.get_mapped ();
        bool active = false;
        Adw.Dialog visible_dialog = null;

        var root = widget.root;
        if (root is Gtk.Window) {
            var window = root as Gtk.Window;

            visible_dialog = WidgetUtils.get_visible_dialog (window);
            active = window.is_active;
        }

        input_enabled = mapped && active && visible_dialog == null;

        if (input_enabled)
            return;

        foreach (var dir in InputDirection.all ())
            dpad_pressed[dir] = false;

        analog_direction = null;
        analog_distance = 0;

        if (repeat_delay_cb_id > 0) {
            Source.remove (repeat_delay_cb_id);
            repeat_delay_cb_id = 0;
        }

        if (repeat_cb_id > 0) {
            Source.remove (repeat_cb_id);
            repeat_cb_id = 0;
        }
    }
}
