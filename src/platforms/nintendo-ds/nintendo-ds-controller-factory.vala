// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.NintendoDs.Controller : Highscore.Controller {
    private DpadControl dpad;
    private ButtonControl a;
    private ButtonControl b;
    private ButtonControl x;
    private ButtonControl y;
    private ButtonControl l;
    private ButtonControl r;
    private ButtonControl select;
    private ButtonControl start;
    private PointerControl touchscreen;

    public Controller (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Nintendo DS");

        dpad = new DpadControl ("dpad", _("Control Pad"));
        add_control ("dpad", dpad);

        a = new ButtonControl ("a", _("A Button"));
        b = new ButtonControl ("b", _("B Button"));
        x = new ButtonControl ("x", _("X Button"));
        y = new ButtonControl ("y", _("Y Button"));
        add_controls ("face-buttons", a, b, x, y, null);

        l = new ButtonControl ("l", _("L Button"));
        r = new ButtonControl ("r", _("R Button"));
        add_controls ("shoulder-buttons", l, r, null);

        select = new ButtonControl ("select", _("Select"));
        start  = new ButtonControl ("start",  _("Start"));
        add_controls ("menu", select, start, null);

        touchscreen = new PointerControl ("touchscreen", _("Touchscreen"));
        add_control ("touchscreen", touchscreen);
        set_for_screen (ScreenSet.TOUCH_ID, touchscreen);

        var shortcut = new ButtonControl ("swap-screens", _("Swap Screens"));
        shortcut.activate.connect (swap_screens_cb);
        add_control ("shortcuts", shortcut);

        shortcut = new ButtonControl ("toggle-mic", _("Toggle Mic"));
        shortcut.activate.connect (toggle_mic_cb);
        add_control ("shortcuts", shortcut);

        left_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Spacing (2),
                new ControllerLayout.Section ("shoulder-buttons", { "l" }),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (2),
            }),
        });

        right_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Spacing (2),
                new ControllerLayout.Section ("shoulder-buttons", { "r" }),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
                new ControllerLayout.Spacing (2),
            }),
        });

        bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("shortcuts"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("touchscreen"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("menu"),
            }),
        });

    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.NintendoDsButton.UP,     dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.NintendoDsButton.DOWN,   dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.NintendoDsButton.LEFT,   dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.NintendoDsButton.RIGHT,  dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.NintendoDsButton.A,      a.get_pressed ());
        set_bit (ref buttons, Hs.NintendoDsButton.B,      b.get_pressed ());
        set_bit (ref buttons, Hs.NintendoDsButton.X,      x.get_pressed ());
        set_bit (ref buttons, Hs.NintendoDsButton.Y,      y.get_pressed ());
        set_bit (ref buttons, Hs.NintendoDsButton.SELECT, select.get_pressed ());
        set_bit (ref buttons, Hs.NintendoDsButton.START,  start.get_pressed ());
        set_bit (ref buttons, Hs.NintendoDsButton.L,      l.get_pressed ());
        set_bit (ref buttons, Hs.NintendoDsButton.R,      r.get_pressed ());

        state->nintendo_ds.buttons = buttons;

        state->nintendo_ds.touch_pressed = touchscreen.get_pressed ();

        if (state->nintendo_ds.touch_pressed) {
            state->nintendo_ds.touch_x = touchscreen.get_x ();
            state->nintendo_ds.touch_y = touchscreen.get_y ();
        }
    }

    private void swap_screens_cb (bool pressed) {
        if (!pressed || runner == null || runner.paused)
            return;

        var delegate = runner.delegate as RunnerDelegate;
        delegate.swap_screens ();
    }

    private void toggle_mic_cb (bool pressed) {
        if (runner == null)
            return;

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

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "nintendo-ds")
            return new Controller (platform, game, runner, player, id);

        return null;
    }
}
