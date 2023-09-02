// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.MasterSystemRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.MasterSystemButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.MasterSystemButton> button_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.MasterSystemButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]    = UP;
        key_mapping[Linux.Input.KEY_DOWN]  = DOWN;
        key_mapping[Linux.Input.KEY_LEFT]  = LEFT;
        key_mapping[Linux.Input.KEY_RIGHT] = RIGHT;
        key_mapping[Linux.Input.KEY_S]     = ONE;
        key_mapping[Linux.Input.KEY_D]     = TWO;

        button_mapping = new HashTable<Gamepad.Button, Hs.MasterSystemButton> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.UP]    = UP;
        button_mapping[Gamepad.Button.DOWN]  = DOWN;
        button_mapping[Gamepad.Button.LEFT]  = LEFT;
        button_mapping[Gamepad.Button.RIGHT] = RIGHT;
        button_mapping[Gamepad.Button.SOUTH] = ONE;
        button_mapping[Gamepad.Button.EAST]  = TWO;
    }

    private void set_button_state (uint player, Hs.MasterSystemButton button, bool pressed) {
        MasterSystemInputData* input_data = runner.input_buffer.get_input_data ();

        runner.input_buffer.lock ();
        input_data->buttons[
            input_data->get_button_index (player, button)
        ] = pressed;
        runner.input_buffer.invalidate ();
        runner.input_buffer.unlock ();
    }

    private void set_pause_button_state (bool pressed) {
        MasterSystemInputData* input_data = runner.input_buffer.get_input_data ();

        runner.input_buffer.lock ();
        input_data->pause_button = pressed;
        runner.input_buffer.invalidate ();
        runner.input_buffer.unlock ();
    }

    public override bool key_pressed (int keycode) {
        if (keycode in key_mapping) {
            set_button_state (0, key_mapping[keycode], true);
            return true;
        }

        if (keycode == Linux.Input.KEY_ENTER) {
            set_pause_button_state (true);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        if (keycode in key_mapping)
            set_button_state (0, key_mapping[keycode], false);

        if (keycode == Linux.Input.KEY_ENTER)
            set_pause_button_state (false);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        if (button in button_mapping)
            set_button_state (0, button_mapping[button], true);

        if (button == START)
            set_pause_button_state (true);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        if (button in button_mapping)
            set_button_state (0, button_mapping[button], false);

        if (button == START)
            set_pause_button_state (false);
    }
}
