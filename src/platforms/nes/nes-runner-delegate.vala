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

    construct {
        _cursor = new Gdk.Cursor.from_name ("cell", null);
    }

    public override void start () {
        var nes_core = runner.core as Hs.NesCore;

        accessory = nes_core.get_accessory ();

        notify_property ("uses-pointer");
    }

    public override int map_key_to_button (int keycode) {
        switch (keycode) {
        case Linux.Input.KEY_UP:
            return Hs.NesButton.UP;
        case Linux.Input.KEY_DOWN:
            return Hs.NesButton.DOWN;
        case Linux.Input.KEY_LEFT:
            return Hs.NesButton.LEFT;
        case Linux.Input.KEY_RIGHT:
            return Hs.NesButton.RIGHT;
        case Linux.Input.KEY_D:
            return Hs.NesButton.A;
        case Linux.Input.KEY_S:
            return Hs.NesButton.B;
        case Linux.Input.KEY_ENTER:
            return Hs.NesButton.START;
        case Linux.Input.KEY_BACKSPACE:
            return Hs.NesButton.SELECT;
        }

        return -1;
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
