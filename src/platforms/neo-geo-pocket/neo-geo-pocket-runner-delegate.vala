// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.NeoGeoPocketRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.NeoGeoPocketButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.NeoGeoPocketButton> button_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.NeoGeoPocketButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]        = UP;
        key_mapping[Linux.Input.KEY_DOWN]      = DOWN;
        key_mapping[Linux.Input.KEY_LEFT]      = LEFT;
        key_mapping[Linux.Input.KEY_RIGHT]     = RIGHT;
        key_mapping[Linux.Input.KEY_S]         = A;
        key_mapping[Linux.Input.KEY_D]         = B;
        key_mapping[Linux.Input.KEY_ENTER]     = OPTION;

        button_mapping = new HashTable<Gamepad.Button, Hs.NeoGeoPocketButton> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.UP]     = UP;
        button_mapping[Gamepad.Button.DOWN]   = DOWN;
        button_mapping[Gamepad.Button.LEFT]   = LEFT;
        button_mapping[Gamepad.Button.RIGHT]  = RIGHT;
        button_mapping[Gamepad.Button.SOUTH]  = A;
        button_mapping[Gamepad.Button.EAST]   = B;
        button_mapping[Gamepad.Button.START]  = OPTION;
    }

    private void set_button_state (Hs.NeoGeoPocketButton button, bool pressed) {
        NeoGeoPocketInputData* input_data = runner.input_buffer.get_input_data ();

        runner.input_buffer.lock ();
        input_data->buttons[button] = pressed;
        runner.input_buffer.invalidate ();
        runner.input_buffer.unlock ();
    }

    public override bool key_pressed (int keycode) {
        if (keycode in key_mapping) {
            set_button_state (key_mapping[keycode], true);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        if (keycode in key_mapping)
            set_button_state (key_mapping[keycode], false);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        if (button in button_mapping)
            set_button_state (button_mapping[button], true);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        if (button in button_mapping)
            set_button_state (button_mapping[button], false);
    }
}
