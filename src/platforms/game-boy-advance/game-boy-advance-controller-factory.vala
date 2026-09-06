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

internal class Highscore.GameBoyAdvance.ControllerFactory : Highscore.ControllerFactory {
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
