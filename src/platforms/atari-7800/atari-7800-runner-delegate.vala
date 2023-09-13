// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Atari7800RunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.Atari7800JoystickButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.Atari7800JoystickButton> button_mapping;

    private Hs.Atari7800Controller controllers[2];
    private Hs.Atari7800Difficulty difficulty[2];

    construct {
        key_mapping = new HashTable<int, Hs.Atari7800JoystickButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]    = UP;
        key_mapping[Linux.Input.KEY_DOWN]  = DOWN;
        key_mapping[Linux.Input.KEY_LEFT]  = LEFT;
        key_mapping[Linux.Input.KEY_RIGHT] = RIGHT;
        key_mapping[Linux.Input.KEY_S]     = ONE;
        key_mapping[Linux.Input.KEY_D]     = TWO;

        button_mapping = new HashTable<Gamepad.Button, Hs.Atari7800JoystickButton> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.UP]    = UP;
        button_mapping[Gamepad.Button.DOWN]  = DOWN;
        button_mapping[Gamepad.Button.LEFT]  = LEFT;
        button_mapping[Gamepad.Button.RIGHT] = RIGHT;
        button_mapping[Gamepad.Button.SOUTH] = ONE;
        button_mapping[Gamepad.Button.EAST]  = TWO;
    }

    public override async void after_load () throws Error {
        var atari_proxy = runner.platform_proxy as Atari7800Proxy;

        controllers[0] = yield atari_proxy.get_controller (0);
        controllers[1] = yield atari_proxy.get_controller (1);

        if (controllers[0] == LIGHTGUN || controllers[1] == LIGHTGUN) {
            runner.uses_pointer = true;

            var screen = new Screen (0, {{ 0, 0 }, { 1, 1 }});
            screen.cursor = CROSSHAIR;
            runner.set_screens ({ screen });
        }
    }

    public override async void after_reset () throws Error {
        var atari_proxy = runner.platform_proxy as Atari7800Proxy;

        set_difficulty (0, yield atari_proxy.get_default_difficulty (0));
        set_difficulty (1, yield atari_proxy.get_default_difficulty (1));
    }

    public override async void save_state (KeyFile metadata) throws Error {
        string[] names = { "Left", "Right" };
        for (int i = 0; i < Hs.ATARI_7800_MAX_PLAYERS; i++) {
            var name = names[i];
            var diff_str = "";

            switch (difficulty[0]) {
                case ADVANCED:
                    diff_str = "Advanced";
                    break;
                case BEGINNER:
                    diff_str = "Beginner";
                    break;
                default:
                    assert_not_reached ();
            }

            metadata.set_string ("Atari 7800", @"$name Difficulty", diff_str);
        }
    }

    public override async void load_state (KeyFile metadata) throws Error {
        string[] names = { "Left", "Right" };
        for (int i = 0; i < Hs.ATARI_7800_MAX_PLAYERS; i++) {
            var name = names[i];
            Hs.Atari7800Difficulty diff;
            string diff_str;

            try {
                diff_str = metadata.get_string ("Atari 7800", @"$name Difficulty");
            } catch (KeyFileError e) {
                diff_str = "Advanced";
            }

            if (diff_str == "Advanced") {
                diff = ADVANCED;
            } else if (diff_str == "Beginner") {
                diff = BEGINNER;
            } else {
                warning ("Unsupported Atari 7800 difficulty: %s", diff_str);
                diff = ADVANCED;
            }

            set_difficulty (i, diff);
        }
    }

    private void set_joystick_state (uint player, Hs.Atari7800JoystickButton button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->atari_7800.joystick[player], button, pressed);
        });
    }

    private void set_difficulty (uint player, Hs.Atari7800Difficulty difficulty) {
        this.difficulty[player] = difficulty;
        runner.input_buffer.modify_input_state (state => {
            state->atari_7800.difficulty[player] = difficulty;
        });
    }

    private void set_pause_button_state (bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_7800.pause_button = pressed;
        });
    }

    private void set_select_button_state (bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_7800.select_button = pressed;
        });
    }

    private void set_reset_button_state (bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_7800.reset_button = pressed;
        });
    }

    private void set_lightgun_state (bool fire, double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_7800.lightgun_fire = fire;
            state->atari_7800.lightgun_x = x;
            state->atari_7800.lightgun_y = y;
        });
    }

    public override bool key_pressed (int keycode) {
        if (keycode in key_mapping) {
            set_joystick_state (0, key_mapping[keycode], true);
            return true;
        }

        if (keycode == Linux.Input.KEY_W) {
            set_reset_button_state (true);
            return true;
        }

        if (keycode == Linux.Input.KEY_BACKSPACE) {
            set_select_button_state (true);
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
            set_joystick_state (0, key_mapping[keycode], false);

        if (keycode == Linux.Input.KEY_1)
            set_difficulty (0, ADVANCED);
        if (keycode == Linux.Input.KEY_2)
            set_difficulty (0, BEGINNER);

        if (keycode == Linux.Input.KEY_3)
            set_difficulty (1, ADVANCED);
        if (keycode == Linux.Input.KEY_4)
            set_difficulty (1, BEGINNER);

        if (keycode == Linux.Input.KEY_W)
            set_pause_button_state (false);
        if (keycode == Linux.Input.KEY_BACKSPACE)
            set_select_button_state (false);
        if (keycode == Linux.Input.KEY_ENTER)
            set_pause_button_state (false);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        if (button in button_mapping)
            set_joystick_state (0, button_mapping[button], true);

        if (button == NORTH)
            set_reset_button_state (true);
        if (button == SELECT)
            set_select_button_state (true);
        if (button == START)
            set_pause_button_state (true);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        if (button in button_mapping)
            set_joystick_state (0, button_mapping[button], false);

        if (button == L)
            set_difficulty (0, ADVANCED);
        if (button == L2)
            set_difficulty (0, BEGINNER);

        if (button == R)
            set_difficulty (1, ADVANCED);
        if (button == R2)
            set_difficulty (1, BEGINNER);

        if (button == NORTH)
            set_reset_button_state (false);
        if (button == SELECT)
            set_select_button_state (false);
        if (button == START)
            set_pause_button_state (false);
    }

    public override bool drag_begin (int screen_id, double x, double y) {
        if (controllers[0] == LIGHTGUN || controllers[1] == LIGHTGUN)
            set_lightgun_state (true, x, y);

        return true;
    }

    public override void drag_update (double x, double y) {
        if (controllers[0] == LIGHTGUN || controllers[1] == LIGHTGUN)
            set_lightgun_state (true, x, y);
    }

    public override void drag_end (double x, double y) {
        if (controllers[0] == LIGHTGUN || controllers[1] == LIGHTGUN)
            set_lightgun_state (false, x, y);
    }
}
