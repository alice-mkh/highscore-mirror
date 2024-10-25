// This file is part of Highscore. License: GPL-3.0-or-later

public abstract class Highscore.ControlHandler {
    protected unowned Runner runner;
    protected uint player;
    protected Control control;

    public string get_id () {
        return control.id;
    }

    public abstract bool add_key (int keycode, string? qualifier);
    public abstract bool add_button (GamepadButtonPair pair, string? qualifier);
    public abstract bool add_stick (Gamepad.Stick stick, InputDirection? direction, string? qualifier);

    public abstract void key_pressed (int keycode);
    public abstract void key_released (int keycode);

    public abstract void button_pressed (GamepadButtonPair pair);
    public abstract void button_released (GamepadButtonPair pair);

    public abstract void stick_moved (Gamepad.Stick stick, double x, double y);

    public static ControlHandler create (Runner runner, uint player, Control control) {
        switch (control.get_control_type ()) {
            case BUTTON:
               return new ButtonHandler (runner, player, control);
            case DPAD:
                return new DpadHandler (runner, player, control);
            case STICK:
                return new StickHandler (runner, player, control);
            case ROTARY:
                return new RotaryHandler (runner, player, control);
            default:
                assert_not_reached ();
        }
    }
}
