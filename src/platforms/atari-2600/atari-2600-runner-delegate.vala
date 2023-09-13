// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Atari2600RunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.Atari2600JoystickButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.Atari2600JoystickButton> button_mapping;

    private Hs.Atari2600Controller controllers[2];
    private Hs.Atari2600TVType tv_type;
    private Hs.Atari2600Difficulty difficulty[2];

    private bool left_pressed;
    private bool right_pressed;
    private double axis_value;

    construct {
        key_mapping = new HashTable<int, Hs.Atari2600JoystickButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]    = UP;
        key_mapping[Linux.Input.KEY_DOWN]  = DOWN;
        key_mapping[Linux.Input.KEY_LEFT]  = LEFT;
        key_mapping[Linux.Input.KEY_RIGHT] = RIGHT;
        key_mapping[Linux.Input.KEY_S]     = FIRE;
        key_mapping[Linux.Input.KEY_D]     = FIRE_5;
        key_mapping[Linux.Input.KEY_A]     = FIRE_9;

        button_mapping = new HashTable<Gamepad.Button, Hs.Atari2600JoystickButton> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.UP]    = UP;
        button_mapping[Gamepad.Button.DOWN]  = DOWN;
        button_mapping[Gamepad.Button.LEFT]  = LEFT;
        button_mapping[Gamepad.Button.RIGHT] = RIGHT;
        button_mapping[Gamepad.Button.SOUTH] = FIRE;
        button_mapping[Gamepad.Button.EAST]  = FIRE_5;
        button_mapping[Gamepad.Button.WEST]  = FIRE_9;
    }

    public override async void after_load () throws Error {
        var atari_proxy = runner.platform_proxy as Atari2600Proxy;

        controllers[0] = yield atari_proxy.get_controller (0);
        controllers[1] = yield atari_proxy.get_controller (1);
    }

    public override async void after_reset () throws Error {
        var atari_proxy = runner.platform_proxy as Atari2600Proxy;

        set_tv_type (COLOR);
        set_difficulty (0, yield atari_proxy.get_default_difficulty (0));
        set_difficulty (1, yield atari_proxy.get_default_difficulty (1));
    }

    public override async void save_state (KeyFile metadata) throws Error {
        var tv_type_str = "";

        switch (tv_type) {
            case COLOR:
                tv_type_str = "Color";
                break;
            case BLACK_WHITE:
                tv_type_str = "Black & White";
                break;
            default:
                assert_not_reached ();
        }

        metadata.set_string ("Atari 2600", "TV Type", tv_type_str);

        string[] names = { "Left", "Right" };
        for (int i = 0; i < Hs.ATARI_2600_MAX_PLAYERS; i++) {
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

            metadata.set_string ("Atari 2600", @"$name Difficulty", diff_str);
        }
    }

    public override async void load_state (KeyFile metadata) throws Error {
        Hs.Atari2600TVType tv_type;
        string tv_type_str;

        try {
            tv_type_str = metadata.get_string ("Atari 2600", "TV Type");
        } catch (KeyFileError e) {
            tv_type_str = "Color";
        }

        if (tv_type_str == "Color") {
            tv_type = COLOR;
        } else if (tv_type_str == "Black & White") {
            tv_type = BLACK_WHITE;
        } else {
            warning ("Unsupported Atari 2600 TV type: %s", tv_type_str);
            tv_type = COLOR;
        }

        set_tv_type (tv_type);

        string[] names = { "Left", "Right" };
        for (int i = 0; i < Hs.ATARI_2600_MAX_PLAYERS; i++) {
            var name = names[i];
            Hs.Atari2600Difficulty diff;
            string diff_str;

            try {
                diff_str = metadata.get_string ("Atari 2600", @"$name Difficulty");
            } catch (KeyFileError e) {
                diff_str = "Advanced";
            }

            if (diff_str == "Advanced") {
                diff = ADVANCED;
            } else if (diff_str == "Beginner") {
                diff = BEGINNER;
            } else {
                warning ("Unsupported Atari 2600 difficulty: %s", diff_str);
                diff = ADVANCED;
            }

            set_difficulty (i, diff);
        }
    }

    private void set_joystick_state (uint player, Hs.Atari2600JoystickButton button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->atari_2600.joystick[player], button, pressed);
        });
    }

    private void set_driving_fire_state (uint player, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.driving_fire[player] = pressed;
        });
    }

    private void set_driving_axis_state (uint player, double axis) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.driving_axis[player] = axis;
        });
    }

    private void set_paddle_fire_state (uint player, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.paddle_fire[player] = pressed;
        });
    }

    private void set_paddle_axis_state (uint player, double axis) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.paddle_axis[player] = axis;
        });
    }

    private void set_tv_type (Hs.Atari2600TVType type) {
        tv_type = type;
        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.tv_type = type;
        });
    }

    private void set_difficulty (uint player, Hs.Atari2600Difficulty difficulty) {
        this.difficulty[player] = difficulty;
        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.difficulty[player] = difficulty;
        });
    }

    private void set_select_switch_state (bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.select_switch = pressed;
        });
    }

    private void set_reset_switch_state (bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.reset_switch = pressed;
        });
    }

    private void set_driving_or_paddle_fire_state (uint player, bool pressed) {
        if (controllers[player] == DRIVING)
            set_driving_fire_state (player, pressed);
        else
            set_paddle_fire_state (player, pressed);
    }

    private void update_axis () {
        double value = axis_value;

        if (left_pressed)
            value = -1;
        else if (right_pressed)
            value = 1;

        if (controllers[0] == DRIVING)
            set_driving_axis_state (0, value);
        else
            set_paddle_axis_state (0, value);
    }

    public override bool key_pressed (int keycode) {
        switch (controllers[0]) {
            case NONE:
                break;
            case JOYSTICK:
                if (keycode in key_mapping) {
                    set_joystick_state (0, key_mapping[keycode], true);
                    return true;
                }
                break;
            case DRIVING:
            case PADDLES:
                if (keycode == Linux.Input.KEY_LEFT) {
                    left_pressed = true;
                    update_axis ();
                    return true;
                }
                if (keycode == Linux.Input.KEY_RIGHT) {
                    right_pressed = true;
                    update_axis ();
                    return true;
                }
                if (keycode == Linux.Input.KEY_S) {
                    set_driving_or_paddle_fire_state (0, true);
                    return true;
                }
                break;
        }


        if (keycode == Linux.Input.KEY_BACKSPACE) {
            set_select_switch_state (true);
            return true;
        }

        if (keycode == Linux.Input.KEY_ENTER) {
            set_reset_switch_state (true);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        switch (controllers[0]) {
            case NONE:
                break;
            case JOYSTICK:
                if (keycode in key_mapping)
                    set_joystick_state (0, key_mapping[keycode], false);
                break;
            case DRIVING:
            case PADDLES:
                if (keycode == Linux.Input.KEY_LEFT) {
                    left_pressed = false;
                    update_axis ();
                }
                if (keycode == Linux.Input.KEY_RIGHT) {
                    right_pressed = false;
                    update_axis ();
                }
                if (keycode == Linux.Input.KEY_S)
                    set_driving_or_paddle_fire_state (0, false);
                break;
        }

        if (keycode == Linux.Input.KEY_1)
            set_tv_type (COLOR);
        if (keycode == Linux.Input.KEY_2)
            set_tv_type (BLACK_WHITE);

        if (keycode == Linux.Input.KEY_3)
            set_difficulty (0, ADVANCED);
        if (keycode == Linux.Input.KEY_4)
            set_difficulty (0, BEGINNER);

        if (keycode == Linux.Input.KEY_5)
            set_difficulty (1, ADVANCED);
        if (keycode == Linux.Input.KEY_6)
            set_difficulty (1, BEGINNER);

        if (keycode == Linux.Input.KEY_BACKSPACE)
            set_select_switch_state (false);
        if (keycode == Linux.Input.KEY_ENTER)
            set_reset_switch_state (false);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        switch (controllers[0]) {
            case NONE:
                break;
            case JOYSTICK:
                if (button in button_mapping)
                    set_joystick_state (0, button_mapping[button], true);
                break;
            case DRIVING:
            case PADDLES:
                if (button == LEFT) {
                    left_pressed = true;
                    update_axis ();
                }
                if (button == RIGHT) {
                    right_pressed = true;
                    update_axis ();
                }
                if (button == SOUTH)
                    set_driving_or_paddle_fire_state (0, true);
                break;
        }

        if (button == SELECT)
            set_select_switch_state (true);
        if (button == START)
            set_reset_switch_state (true);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        switch (controllers[0]) {
            case NONE:
                break;
            case JOYSTICK:
                if (button in button_mapping)
                    set_joystick_state (0, button_mapping[button], false);
                break;
            case DRIVING:
            case PADDLES:
                if (button == LEFT) {
                    left_pressed = false;
                    update_axis ();
                }
                if (button == RIGHT) {
                    right_pressed = false;
                    update_axis ();
                }
                if (button == SOUTH)
                    set_driving_or_paddle_fire_state (0, false);
                break;
        }

        if (button == L3)
            set_tv_type (COLOR);
        if (button == R3)
            set_tv_type (BLACK_WHITE);

        if (button == L)
            set_difficulty (0, ADVANCED);
        if (button == L2)
            set_difficulty (0, BEGINNER);

        if (button == R)
            set_difficulty (1, ADVANCED);
        if (button == R2)
            set_difficulty (1, BEGINNER);

        if (button == SELECT)
            set_select_switch_state (false);
        if (button == START)
            set_reset_switch_state (false);
    }

    public override void gamepad_analog_moved (Gamepad gamepad, Gamepad.Analog analog, double x, double y) {
        switch (controllers[0]) {
            case NONE:
            case JOYSTICK:
                break;
            case DRIVING:
            case PADDLES:
                axis_value = x;
                update_axis ();
                break;
        }
    }
}
