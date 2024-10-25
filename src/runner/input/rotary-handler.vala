// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.RotaryHandler : ControlHandler {
    private Gee.HashSet<int>? pressed_keys;
    private HashTable<int, RotaryDirection> key_directions;

    private Gee.HashSet<GamepadButtonPair>? pressed_buttons;
    private HashTable<GamepadButtonPair, RotaryDirection> button_directions;
    private double stick_x[Gamepad.N_STICKS];

    public RotaryHandler (Runner runner, uint player, Control control) {
        this.runner = runner;
        this.player = player;
        this.control = control;
    }

    public override bool add_key (int keycode, string? qualifier) {
        var direction = RotaryDirection.from_string (qualifier);
        if (direction == null)
            return false;

        if (pressed_keys == null) {
            pressed_keys = new Gee.HashSet<int> ();
            key_directions = new HashTable<int, RotaryDirection> (direct_hash, direct_equal);
        }

        key_directions[keycode] = direction;
        return true;
    }

    public override bool add_button (GamepadButtonPair pair, string? qualifier) {
        var direction = RotaryDirection.from_string (qualifier);
        if (direction == null)
            return false;

        if (pressed_buttons == null) {
            pressed_buttons = new Gee.HashSet<GamepadButtonPair> (
                GamepadButtonPair.hash, GamepadButtonPair.equal
            );
            button_directions = new HashTable<GamepadButtonPair, RotaryDirection> (
                GamepadButtonPair.hash, GamepadButtonPair.equal
            );
        }

        button_directions[pair] = direction;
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

    public override void button_pressed (GamepadButtonPair pair) {
        pressed_buttons.add (pair);

        notify_control ();
    }

    public override void button_released (GamepadButtonPair pair) {
        pressed_buttons.remove (pair);

        notify_control ();
    }

    public override void stick_moved (Gamepad.Stick stick, double x, double y) {
        stick_x[stick] = x;

        notify_control ();
    }

    private void notify_control () {
        var rotary = control as RotaryControl;
        double delta = 0;
        double length = 0;

        if (pressed_keys != null) {
            foreach (var key in pressed_keys) {
                var direction = key_directions[key];

                delta += direction.get_direction ();
                length++;
            }
        }

        if (pressed_buttons != null) {
            foreach (var pair in pressed_buttons) {
                var direction = button_directions[pair];

                delta += direction.get_direction ();
                length++;
            }
        }

        for (int i = 0; i < Gamepad.N_STICKS; i++) {
            delta += stick_x[i];

            if (stick_x[i] != 0)
                length++;
        }

        if (length > 0)
            delta /= length;

        rotary.rotated (runner, player, delta);
    }
}
