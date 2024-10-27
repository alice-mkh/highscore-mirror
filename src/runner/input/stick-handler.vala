// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.StickHandler : ControlHandler {
    private Gee.HashSet<int>? pressed_keys;
    private HashTable<int, InputDirection> key_directions;

    private Gee.HashSet<Gamepad.Button>? pressed_buttons;
    private HashTable<Gamepad.Button, InputDirection> button_directions;
    private double stick_x[Gamepad.N_STICKS];
    private double stick_y[Gamepad.N_STICKS];

    public StickHandler (Runner runner, uint player, Control control) {
        this.runner = runner;
        this.player = player;
        this.control = control;
    }

    public override bool add_key (int keycode, string? qualifier) {
        var direction = InputDirection.from_string (qualifier);
        if (direction == null)
            return false;

        if (pressed_keys == null) {
            pressed_keys = new Gee.HashSet<int> ();
            key_directions = new HashTable<int, InputDirection> (direct_hash, direct_equal);
        }

        key_directions[keycode] = direction;
        return true;
    }

    public override bool add_button (Gamepad.Button button, string? qualifier) {
        var direction = InputDirection.from_string (qualifier);
        if (direction == null)
            return false;

        if (pressed_buttons == null) {
            pressed_buttons = new Gee.HashSet<Gamepad.Button> (
                Gamepad.Button.hash, Gamepad.Button.equal
            );
            button_directions = new HashTable<Gamepad.Button, InputDirection> (
                Gamepad.Button.hash, Gamepad.Button.equal
            );
        }

        button_directions[button] = direction;
        return true;
    }

    public override bool add_stick (Gamepad.Stick stick, InputDirection? direction, string? qualifier) {
        assert (direction == null);

        return true;
    }

    public override void key_pressed (int keycode) {
        pressed_keys.add (keycode);

        notify_control ();
    }

    public override void key_released (int keycode) {
        pressed_keys.remove (keycode);

        notify_control ();
    }

    public override void button_pressed (Gamepad.Button button) {
        pressed_buttons.add (button);

        notify_control ();
    }

    public override void button_released (Gamepad.Button button) {
        pressed_buttons.remove (button);

        notify_control ();
    }

    public override void stick_moved (Gamepad.Stick stick, double x, double y) {
        stick_x[stick] = x;
        stick_y[stick] = y;

        notify_control ();
    }

    private void notify_control () {
        var stick = control as StickControl;

        double x = 0, y = 0;

        if (pressed_keys != null) {
            foreach (var key in pressed_keys) {
                var direction = key_directions[key];

                x += direction.get_x ();
                y += direction.get_y ();
            }
        }

        if (pressed_buttons != null) {
            foreach (var button in pressed_buttons) {
                var direction = button_directions[button];

                x += direction.get_x ();
                y += direction.get_y ();
            }
        }

        double length = Math.sqrt (x * x + y * y);
        if (length > 1) {
            x /= length;
            y /= length;
        }

        for (int i = 0; i < Gamepad.N_STICKS; i++) {
            x += stick_x[i];
            y += stick_y[i];
        }

        length = Math.sqrt (x * x + y * y);
        if (length > 1) {
            x /= length;
            y /= length;
        }

        stick.moved (runner, player, x, y);
    }
}
