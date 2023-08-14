// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.NesRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.NesButton> key_mapping;
    private Hs.NesAccessory accessory;

    private Gtk.ToggleButton mic_button;

    construct {
        key_mapping = new HashTable<int, Hs.NesButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP] = Hs.NesButton.UP;
        key_mapping[Linux.Input.KEY_DOWN] = Hs.NesButton.DOWN;
        key_mapping[Linux.Input.KEY_LEFT] = Hs.NesButton.LEFT;
        key_mapping[Linux.Input.KEY_RIGHT] = Hs.NesButton.RIGHT;
        key_mapping[Linux.Input.KEY_S] = Hs.NesButton.B;
        key_mapping[Linux.Input.KEY_D] = Hs.NesButton.A;
        key_mapping[Linux.Input.KEY_ENTER] = Hs.NesButton.START;
        key_mapping[Linux.Input.KEY_BACKSPACE] = Hs.NesButton.SELECT;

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
