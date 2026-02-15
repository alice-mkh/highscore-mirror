// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.DpadHandler : ControlHandler {
    private const double TRIGGER_THRESHOLD = 0.8;
    private const double STICK_DEADZONE = 0.5;
    private const double DIAGONAL_AREA = Math.PI / 5;

    private struct TriggerData {
        InputDirection direction;
        bool active;
    }

    private struct StickData {
        bool active_directions[InputDirection.N_DIRECTIONS];
    }

    private struct DirectionData {
        Gee.HashSet<Keyboard.Key>? keys;
        Gee.HashSet<Gamepad.Button>? buttons;
        GenericSet<string>? touch;
    }

    private DirectionData direction_data[InputDirection.N_DIRECTIONS];

    private HashTable<Keyboard.Key, InputDirection> key_directions;
    private HashTable<Gamepad.Button, InputDirection> button_directions;

    private TriggerData? triggers[Gamepad.N_TRIGGERS];
    private StickData? sticks[Gamepad.N_STICKS];
    private HashTable<string, InputDirection> touch_directions;
    private HashTable<string, StickData?> touch_sticks;

    private bool last_active[InputDirection.N_DIRECTIONS];

    public DpadHandler (Runner runner, uint player, Control control) {
        this.runner = runner;
        this.player = player;
        this.control = control;
    }

    public override bool add_key (Keyboard.Key key, string? qualifier) {
        var direction = InputDirection.from_string (qualifier);
        if (direction == null)
            return false;

        if (direction_data[0].keys == null) {
            foreach (var dir in InputDirection.all ())
                direction_data[dir].keys = new Gee.HashSet<Keyboard.Key> ();

            key_directions = new HashTable<Keyboard.Key, InputDirection> (
                direct_hash, direct_equal
            );
        }

        key_directions[key] = direction;
        return true;
    }

    public override bool add_button (Gamepad.Button button, string? qualifier) {
        var direction = InputDirection.from_string (qualifier);
        if (direction == null)
            return false;

        if (direction_data[(int) direction].buttons == null) {
            direction_data[(int) direction].buttons = new Gee.HashSet<Gamepad.Button> (
                Gamepad.Button.hash, Gamepad.Button.equal
            );
        }

        if (button_directions == null) {
            button_directions = new HashTable<Gamepad.Button, InputDirection> (
                Gamepad.Button.hash, Gamepad.Button.equal
            );
        }

        button_directions[button] = direction;
        return true;
    }

    public override bool add_trigger (Gamepad.Trigger trigger, string? qualifier) {
        var direction = InputDirection.from_string (qualifier);
        if (direction == null)
            return false;

        if (triggers[trigger] == null)
            triggers[trigger] = {};

        triggers[trigger].direction = direction;

        return true;
    }

    public override bool add_stick (Gamepad.Stick stick, InputDirection? direction, string? qualifier) {
        assert (direction == null);

        if (sticks[stick] == null)
            sticks[stick] = {};

        return true;
    }

    public override bool add_pointer (int screen_id) {
        return false;
    }

    public override bool add_touch (string element, Control.ControlType control_type, string? qualifier) {
        if (control_type == DPAD || control_type == BUTTON) {
            foreach (var direction in InputDirection.all ()) {
                if (direction_data[direction].touch == null) {
                    direction_data[direction].touch = new GenericSet<string> (
                        str_hash, str_equal
                    );
                }
            }

            if (touch_directions == null) {
                touch_directions = new HashTable<string, InputDirection> (
                    str_hash, str_equal
                );
            }

            if (control_type == BUTTON) {
                var direction = InputDirection.from_string (qualifier);
                if (direction == null)
                    return false;

                touch_directions[element] = direction;
            }

            return true;
        }

        if (control_type == STICK) {
            if (qualifier != null)
                return false;

            if (touch_sticks == null)
                touch_sticks = new HashTable<string, StickData?> (str_hash, str_equal);

            touch_sticks[element] = {};

            return true;
        }

        return false;
    }

    public override void key_pressed (Keyboard.Key key) {
        if (!(key in key_directions))
            return;

        var direction = key_directions[key];
        bool was_active = is_active (direction);
        var keys = direction_data[direction].keys;

        keys.add (key);

        if (!was_active)
            notify_control ();
    }

    public override void key_released (Keyboard.Key key) {
        if (!(key in key_directions))
            return;

        var direction = key_directions[key];
        var keys = direction_data[direction].keys;

        keys.remove (key);

        if (!is_active (direction))
            notify_control ();
    }

    public override void button_pressed (Gamepad.Button button) {
        if (!(button in button_directions))
            return;

        var direction = button_directions[button];
        bool was_active = is_active (direction);
        var buttons = direction_data[direction].buttons;

        buttons.add (button);

        if (!was_active)
            notify_control ();
    }

    public override void button_released (Gamepad.Button button) {
        if (!(button in button_directions))
            return;

        var direction = button_directions[button];
        var buttons = direction_data[direction].buttons;

        buttons.remove (button);

        if (!is_active (direction))
            notify_control ();
    }

    public override void trigger_moved (Gamepad.Trigger trigger, double pressure) {
        if (triggers[trigger] == null)
            return;

        bool was_active = triggers[trigger].active;
        bool active = pressure > TRIGGER_THRESHOLD;
        if (was_active == active)
            return;

        triggers[trigger].active = active;

        notify_control ();
    }

    public override void stick_moved (Gamepad.Stick stick, double x, double y) {
        double length = Math.sqrt (x * x + y * y);
        double angle = Math.atan2 (y, x);

        for (int i = 0; i < InputDirection.N_DIRECTIONS; i++) {
            bool active = length > STICK_DEADZONE &&
                AnalogUtils.is_pointing_at_direction (angle, DIAGONAL_AREA, i);

            sticks[stick].active_directions[i] = active;
        }

        notify_control ();
    }

    public override void drag_begin (double x, double y) {}
    public override void drag_update (double x, double y) {}
    public override void drag_end () {}

    public override void touch_button_pressed (string element, string? qualifier) {
        InputDirection direction;

        if (qualifier != null) {
            var dir = InputDirection.from_string (qualifier);
            if (dir == null)
                return;

            direction = dir;
        } else {
            if (!(element in touch_directions))
                return;

            direction = touch_directions[element];
        }

        bool was_active = is_active (direction);
        var touch = direction_data[direction].touch;

        touch.add (element);

        if (!was_active)
            notify_control ();
    }

    public override void touch_button_released (string element, string? qualifier) {
        InputDirection direction;

        if (qualifier != null) {
            var dir = InputDirection.from_string (qualifier);
            if (dir == null)
                return;

            direction = dir;
        } else {
            if (!(element in touch_directions))
                return;

            direction = touch_directions[element];
        }

        var touch = direction_data[direction].touch;
        if (touch == null)
            return;

        touch.remove (element);

        if (!is_active (direction))
            notify_control ();
    }

    public override void touch_stick_moved (string element, double x, double y) {
        double length = Math.sqrt (x * x + y * y);
        double angle = Math.atan2 (y, x);

        for (int i = 0; i < InputDirection.N_DIRECTIONS; i++) {
            bool active = length > STICK_DEADZONE &&
                AnalogUtils.is_pointing_at_direction (angle, DIAGONAL_AREA, i);

            touch_sticks[element].active_directions[i] = active;
        }

        notify_control ();
    }

    public override void touch_clear (string element) {
        if (touch_directions != null) {
            foreach (var direction in InputDirection.all ())
                touch_button_released (element, direction.to_string ());
        }

        if (touch_sticks != null && element in touch_sticks)
            touch_stick_moved (element, 0, 0);
    }

    private bool is_active (InputDirection direction) {
        for (int i = 0; i < Gamepad.N_TRIGGERS; i++) {
            if (triggers[i] == null || triggers[i].direction != direction)
                continue;

            if (triggers[i].active)
                return true;
        }

        for (int i = 0; i < Gamepad.N_STICKS; i++) {
            if (sticks[i] == null)
                continue;

            if (sticks[i].active_directions[direction])
                return true;
        }

        if (touch_sticks != null) {
            foreach (var data in touch_sticks.get_values ()) {
                if (data.active_directions[direction])
                    return true;
            }
        }

        var keys = direction_data[direction].keys;
        var buttons = direction_data[direction].buttons;
        var touch = direction_data[direction].touch;

        return (keys != null && keys.size > 0) ||
               (buttons != null && buttons.size > 0) ||
               (touch != null && touch.length > 0);
    }

    private void notify_control () {
        notify_for_directions (UP, DOWN);
        notify_for_directions (LEFT, RIGHT);
    }

    private void notify_for_directions (InputDirection dir1, InputDirection dir2) {
        var dpad = control as DpadControl;

        bool old_active1 = last_active[dir1];
        bool old_active2 = last_active[dir2];

        bool new_active1 = is_active (dir1);
        bool new_active2 = is_active (dir2);

        if (old_active1 == new_active1 && old_active2 == new_active2)
            return;

        if (new_active1 && new_active2) {
            new_active1 = false;
            new_active2 = false;
        }

        if (old_active1 != new_active1)
            dpad.activate (runner, player, dir1, new_active1);

        if (old_active2 != new_active2)
            dpad.activate (runner, player, dir2, new_active2);

        last_active[dir1] = new_active1;
        last_active[dir2] = new_active2;
    }
}
