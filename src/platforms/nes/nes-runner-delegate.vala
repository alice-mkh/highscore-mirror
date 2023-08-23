// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.NesRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.NesButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.NesButton> button_mapping;
    private Hs.NesAccessory accessory;

    private Gtk.ToggleButton mic_button;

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

        mic_button = new Gtk.ToggleButton () {
            icon_name = "audio-input-microphone-symbolic",
        };

        mic_button.notify["active"].connect (() => {
            var nes_core = runner.core as Hs.NesCore;

            if (mic_button.active)
                nes_core.set_mic_level (LOUD);
            else
                nes_core.set_mic_level (QUIET);
        });
    }

    public override void start () {
        var nes_core = runner.core as Hs.NesCore;

        accessory = nes_core.get_accessory ();

        if (accessory == ZAPPER) {
            runner.uses_pointer = true;
            runner.cursor = CROSSHAIR;
        }

        mic_button.visible = nes_core.get_has_mic ();
    }

    public override void after_reset () {
        mic_button.active = false;
    }

    public override void load_state (KeyFile metadata) throws Error {
        mic_button.active = false;
    }

    public override bool key_pressed (int keycode) {
        var nes_core = runner.core as Hs.NesCore;

        if (keycode in key_mapping) {
            nes_core.button_pressed (0, key_mapping[keycode]);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        var nes_core = runner.core as Hs.NesCore;

        if (keycode in key_mapping)
            nes_core.button_released (0, key_mapping[keycode]);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        var nes_core = runner.core as Hs.NesCore;

        if (button in button_mapping)
            nes_core.button_pressed (0, button_mapping[button]);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        var nes_core = runner.core as Hs.NesCore;

        if (button in button_mapping)
            nes_core.button_released (0, button_mapping[button]);
    }

    public override bool drag_begin (double x, double y) {
        var nes_core = runner.core as Hs.NesCore;

        switch (accessory) {
        case ZAPPER:
            nes_core.zapper_pressed (x, y);
            break;
        default:
            assert_not_reached ();
        }

        return true;
    }

    public override void drag_end (double x, double y) {
        var nes_core = runner.core as Hs.NesCore;

        switch (accessory) {
        case ZAPPER:
            nes_core.zapper_released ();
            break;
        default:
            assert_not_reached ();
        }
    }

    public override Gtk.Widget? get_header_widget () {
        return mic_button;
    }
}
