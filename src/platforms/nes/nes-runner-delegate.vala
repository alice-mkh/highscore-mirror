// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.NesRunnerDelegate : RunnerDelegate {
    public override bool uses_pointer {
        get { return accessory == ZAPPER; }
    }

    private Gdk.Cursor? _cursor;
    private Hs.NesAccessory accessory;
    public override Gdk.Cursor? cursor {
        get { return _cursor; }
    }

    private HashTable<int, Hs.NesButton> key_mapping;

    construct {
        _cursor = new Gdk.Cursor.from_name ("cell", null);

        key_mapping = new HashTable<int, Hs.NesButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]        = Hs.NesButton.UP;
        key_mapping[Linux.Input.KEY_DOWN]      = Hs.NesButton.DOWN;
        key_mapping[Linux.Input.KEY_LEFT]      = Hs.NesButton.LEFT;
        key_mapping[Linux.Input.KEY_RIGHT]     = Hs.NesButton.RIGHT;
        key_mapping[Linux.Input.KEY_S]         = Hs.NesButton.B;
        key_mapping[Linux.Input.KEY_D]         = Hs.NesButton.A;
        key_mapping[Linux.Input.KEY_ENTER]     = Hs.NesButton.START;
        key_mapping[Linux.Input.KEY_BACKSPACE] = Hs.NesButton.SELECT;
    }

    public override void start () {
        var nes_core = runner.core as Hs.NesCore;

        accessory = nes_core.get_accessory ();

        notify_property ("uses-pointer");
    }

    public override bool key_pressed (int keycode) {
        if (keycode in key_mapping) {
            runner.core.button_pressed (1, key_mapping[keycode]);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        if (keycode in key_mapping)
            runner.core.button_released (1, key_mapping[keycode]);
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

    public override Gtk.Widget? create_header_widget () {
        var button = new Gtk.ToggleButton () {
            icon_name = "audio-input-microphone-symbolic",
        };

        button.notify["active"].connect (() => {
            var nes_core = runner.core as Hs.NesCore;

            if (button.active)
                nes_core.set_mic_level (LOUD);
            else
                nes_core.set_mic_level (QUIET);
        });

        return button;
    }
}
