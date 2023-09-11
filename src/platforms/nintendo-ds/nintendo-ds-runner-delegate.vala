// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.NintendoDsRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.NintendoDsButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.NintendoDsButton> button_mapping;

    private const int MAIN_ID = 0;
    private const int TOUCH_ID = 1;

    construct {
        key_mapping = new HashTable<int, Hs.NintendoDsButton> (direct_hash, direct_equal);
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

        button_mapping = new HashTable<Gamepad.Button, Hs.NintendoDsButton> (direct_hash, direct_equal);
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

        runner.uses_pointer = true;

        var top_screen    = new Screen (MAIN_ID,  {{ 0, 0    }, { 1, 0.5f }});
        var bottom_screen = new Screen (TOUCH_ID, {{ 0, 0.5f }, { 1, 0.5f }});
        bottom_screen.cursor = CROSSHAIR;

        runner.set_screens ({ top_screen, bottom_screen });

        var ds_game = runner.game as NintendoDsGame;
        float gap = ds_game.get_screen_gap ();
        runner.set_screen_layout (new VerticalLayout (gap), false);
    }

    private void set_button_state (Hs.NintendoDsButton button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->nintendo_ds.buttons, button, pressed);
        });
    }

    private void set_touch_state (bool pressed, double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            state->nintendo_ds.touch_pressed = pressed;
            state->nintendo_ds.touch_x = x;
            state->nintendo_ds.touch_y = y;
        });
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

    public override bool drag_begin (int screen_id, double x, double y) {
        if (screen_id != TOUCH_ID)
            return false;

        set_touch_state (true, x, y);
        return true;
    }

    public override void drag_update (double x, double y) {
        set_touch_state (true, x, y);
    }

    public override void drag_end (double x, double y) {
        set_touch_state (false, 0, 0);
    }
}
