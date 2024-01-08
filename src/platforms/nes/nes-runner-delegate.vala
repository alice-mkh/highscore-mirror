// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Nes.RunnerDelegate : Highscore.RunnerDelegate {
    private HashTable<int, Hs.NesButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.NesButton> button_mapping;
    private Hs.NesAccessory accessory;

    public bool has_mic { get; private set; }
    public Hs.NesMicLevel mic_level { get; set; }

    construct {
        key_mapping = new HashTable<Gamepad.Button, Hs.NesButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]        = UP;
        key_mapping[Linux.Input.KEY_DOWN]      = DOWN;
        key_mapping[Linux.Input.KEY_LEFT]      = LEFT;
        key_mapping[Linux.Input.KEY_RIGHT]     = RIGHT;
        key_mapping[Linux.Input.KEY_S]         = B;
        key_mapping[Linux.Input.KEY_D]         = A;
        key_mapping[Linux.Input.KEY_ENTER]     = START;
        key_mapping[Linux.Input.KEY_BACKSPACE] = SELECT;

        button_mapping = new HashTable<int, Hs.NesButton> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.UP]     = UP;
        button_mapping[Gamepad.Button.DOWN]   = DOWN;
        button_mapping[Gamepad.Button.LEFT]   = LEFT;
        button_mapping[Gamepad.Button.RIGHT]  = RIGHT;
        button_mapping[Gamepad.Button.SOUTH]  = B;
        button_mapping[Gamepad.Button.EAST]   = A;
        button_mapping[Gamepad.Button.START]  = START;
        button_mapping[Gamepad.Button.SELECT] = SELECT;

        notify["mic-level"].connect (() => {
            runner.input_buffer.modify_input_state (state => {
                state->nes.mic_level = mic_level;
            });
        });
    }

    public override async void after_load () throws Error {
        var nes_proxy = runner.platform_proxy as Proxy;

        accessory = yield nes_proxy.get_accessory ();

        var screen = new Screen (0, {{ 0, 0 }, { 1, 1 }});

        if (accessory == ZAPPER) {
            runner.uses_pointer = true;
            screen.cursor = CROSSHAIR;
        }

        runner.set_screens ({ screen });

        has_mic = yield nes_proxy.get_has_mic ();
    }

    public override async void after_reset () throws Error {
        mic_level = QUIET;
    }

    public override async void load_state (KeyFile metadata) throws Error {
        mic_level = QUIET;
    }

    private void set_button_state (uint player, Hs.NesButton button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->nes.pad_buttons[player], button, pressed);
        });
    }

    private void set_zapper (bool fire, double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            state->nes.accessory_zapper_fire = fire;

            if (fire) {
                state->nes.accessory_zapper_x = x;
                state->nes.accessory_zapper_y = y;
            }
        });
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

    public override bool drag_begin (int screen_id, double x, double y) {
        switch (accessory) {
        case ZAPPER:
            set_zapper (true, x, y);
            break;
        default:
            assert_not_reached ();
        }

        return true;
    }

    public override void drag_end (double x, double y) {
        switch (accessory) {
        case ZAPPER:
            set_zapper (false, 0, 0);
            break;
        default:
            assert_not_reached ();
        }
    }

    public override Gtk.Widget? create_header_widget () {
        var mic_button = new Gtk.ToggleButton () {
            icon_name = "audio-input-microphone-symbolic",
        };

        bind_property ("has-mic", mic_button, "visible", SYNC_CREATE);
        bind_property (
            "mic-level", mic_button, "active",
            SYNC_CREATE | BIDIRECTIONAL,
            (binding, from_value, ref to_value) => {
                to_value = from_value == Hs.NesMicLevel.LOUD;
                return true;
            },
            (binding, from_value, ref to_value) => {
                if (from_value == true)
                    to_value = Hs.NesMicLevel.LOUD;
                else
                    to_value = Hs.NesMicLevel.QUIET;
                return true;
            }
        );

        return mic_button;
    }
}
