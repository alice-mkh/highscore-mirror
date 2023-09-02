// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.SuperNesRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.SuperNesButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.SuperNesButton> button_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.SuperNesButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]        = UP;
        key_mapping[Linux.Input.KEY_DOWN]      = DOWN;
        key_mapping[Linux.Input.KEY_LEFT]      = LEFT;
        key_mapping[Linux.Input.KEY_RIGHT]     = RIGHT;
        key_mapping[Linux.Input.KEY_W]         = X;
        key_mapping[Linux.Input.KEY_A]         = Y;
        key_mapping[Linux.Input.KEY_S]         = B;
        key_mapping[Linux.Input.KEY_D]         = A;
        key_mapping[Linux.Input.KEY_Q]         = L;
        key_mapping[Linux.Input.KEY_E]         = R;
        key_mapping[Linux.Input.KEY_ENTER]     = START;
        key_mapping[Linux.Input.KEY_BACKSPACE] = SELECT;

        button_mapping = new HashTable<Gamepad.Button, Hs.SuperNesButton> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.UP]     = UP;
        button_mapping[Gamepad.Button.DOWN]   = DOWN;
        button_mapping[Gamepad.Button.LEFT]   = LEFT;
        button_mapping[Gamepad.Button.RIGHT]  = RIGHT;
        button_mapping[Gamepad.Button.SOUTH]  = B;
        button_mapping[Gamepad.Button.EAST]   = A;
        button_mapping[Gamepad.Button.WEST]   = Y;
        button_mapping[Gamepad.Button.NORTH]  = X;
        button_mapping[Gamepad.Button.L]      = L;
        button_mapping[Gamepad.Button.R]      = R;
        button_mapping[Gamepad.Button.START]  = START;
        button_mapping[Gamepad.Button.SELECT] = SELECT;
    }

    private void set_button_state (uint player, Hs.SuperNesButton button, bool pressed) {
        SuperNesInputData* input_data = runner.input_buffer.get_input_data ();

        runner.input_buffer.lock ();
        input_data->buttons[
            input_data->get_button_index (player, button)
        ] = pressed;
        runner.input_buffer.invalidate ();
        runner.input_buffer.unlock ();
    }

    public override bool key_pressed (int keycode) {
        if (keycode in key_mapping) {
            set_button_state (0, key_mapping[keycode], true);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        if (keycode in key_mapping)
            set_button_state (0, key_mapping[keycode], false);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        if (button in button_mapping)
            set_button_state (0, button_mapping[button], true);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        if (button in button_mapping)
            set_button_state (0, button_mapping[button], false);
    }
}
