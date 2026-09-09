// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.GameBoyAdvance.Controller : Highscore.Controller {
    private DpadControl dpad;
    private ButtonControl a;
    private ButtonControl b;
    private ButtonControl l;
    private ButtonControl r;
    private ButtonControl select;
    private ButtonControl start;

    public Controller (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Game Boy Advance");

        dpad = new DpadControl ("dpad", _("Control Pad"));
        add_control ("dpad", dpad);

        a = new ButtonControl ("a", _("A Button"));
        b = new ButtonControl ("b", _("B Button"));
        add_controls ("face-buttons", a, b, null);

        l = new ButtonControl ("l", _("L Button"));
        r = new ButtonControl ("r", _("R Button"));
        add_controls ("shoulder-buttons", l, r, null);

        select = new ButtonControl ("select", _("Select"));
        start  = new ButtonControl ("start",  _("Start"));
        add_controls ("menu", select, start, null);

        top_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("shoulder-buttons", { "l" }),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("shoulder-buttons", { "r" }),
            }),
        });

        left_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("dpad"),
            }),
        });

        right_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("face-buttons"),
            }),
        });

        bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("menu"),
                new ControllerLayout.Spacing (),
            }),
        });

        vertical_bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("menu"),
                new ControllerLayout.Spacing (2),
                new ControllerLayout.Section ("face-buttons"),
            }),
        });

        narrow_bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
            }),
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("menu"),
                new ControllerLayout.Spacing (),
            }),
        });
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.GameBoyAdvanceButton.UP,     dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.GameBoyAdvanceButton.DOWN,   dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.GameBoyAdvanceButton.LEFT,   dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.GameBoyAdvanceButton.RIGHT,  dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.GameBoyAdvanceButton.A,      a.get_pressed ());
        set_bit (ref buttons, Hs.GameBoyAdvanceButton.B,      b.get_pressed ());
        set_bit (ref buttons, Hs.GameBoyAdvanceButton.SELECT, select.get_pressed ());
        set_bit (ref buttons, Hs.GameBoyAdvanceButton.START,  start.get_pressed ());
        set_bit (ref buttons, Hs.GameBoyAdvanceButton.L,      l.get_pressed ());
        set_bit (ref buttons, Hs.GameBoyAdvanceButton.R,      r.get_pressed ());

        state->game_boy_advance.buttons = buttons;
    }
}

public class Highscore.GameBoyAdvance.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = GAME_BOY_ADVANCE;

        add_controller_id ("game-boy-advance");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "game-boy-advance")
            return new Controller (platform, game, runner, player, id);

        return null;
    }
}
