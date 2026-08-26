// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.NintendoDs.Controller : Highscore.Controller {
    public Controller (Hs.Platform platform, Game? game, string id) {
        Object (platform: platform, game: game, id: id);
    }

    construct {
        name = _("Nintendo DS");

        add_sections (
            "dpad", "face-buttons", "shoulder-buttons",
            "menu", "touchscreen", "shortcuts", null
        );

        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Control Pad"),
            Hs.NintendoDsButton.UP,
            Hs.NintendoDsButton.DOWN,
            Hs.NintendoDsButton.LEFT,
            Hs.NintendoDsButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "a", _("A Button"), Hs.NintendoDsButton.A,
            "b", _("B Button"), Hs.NintendoDsButton.B,
            "x", _("X Button"), Hs.NintendoDsButton.X,
            "y", _("Y Button"), Hs.NintendoDsButton.Y,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "shoulder-buttons",
            "l", _("L Button"), Hs.NintendoDsButton.L,
            "r", _("R Button"), Hs.NintendoDsButton.R,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "select", _("Select"), Hs.NintendoDsButton.SELECT,
            "start",  _("Start"),  Hs.NintendoDsButton.START,
            null
        );

        var touchscreen = new PointerControl ("touchscreen", _("Touchscreen"));
        touchscreen.pressed.connect (touchscreen_moved_cb);
        touchscreen.moved.connect (touchscreen_moved_cb);
        touchscreen.released.connect (touchscreen_released_cb);
        add_control ("touchscreen", touchscreen);

        set_for_screen (ScreenSet.TOUCH_ID, touchscreen);


        var shortcut = new ButtonControl ("swap-screens", _("Swap Screens"));
        shortcut.activate.connect (swap_screens_cb);
        add_control ("shortcuts", shortcut);

        shortcut = new ButtonControl ("toggle-mic", _("Toggle Mic"));
        shortcut.activate.connect (toggle_mic_cb);
        add_control ("shortcuts", shortcut);
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->nintendo_ds.buttons, button, pressed);
        });
    }

    private static void touchscreen_moved_cb (Runner runner, uint player, double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            state->nintendo_ds.touch_pressed = true;
            state->nintendo_ds.touch_x = x;
            state->nintendo_ds.touch_y = y;
        });
    }

    private static void touchscreen_released_cb (Runner runner, uint player) {
        runner.input_buffer.modify_input_state (state => {
            state->nintendo_ds.touch_pressed = false;
        });
    }

    private static void swap_screens_cb (Runner runner, uint player, bool pressed) {
        if (runner.paused || !pressed)
            return;

        var delegate = runner.delegate as RunnerDelegate;
        delegate.swap_screens ();
    }

    private static void toggle_mic_cb (Runner runner, uint player, bool pressed) {
        var delegate = runner.delegate as RunnerDelegate;

        delegate.mic_active = pressed;
    }
}

public class Highscore.NintendoDs.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = NINTENDO_DS;

        add_controller_id ("nintendo-ds");
    }

    protected override Highscore.Controller? create_controller (string id) {
        if (id == "nintendo-ds")
            return new Controller (platform, game, id);

        return null;
    }
}
