// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.VirtualBoy.Controller : Highscore.Controller {
    private DpadControl ldpad;
    private DpadControl rdpad;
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
        name = _("Virtual Boy");

        ldpad = new DpadControl ("ldpad", _("Left Control Pad"));
        add_control ("ldpad", ldpad);

        rdpad = new DpadControl ("rdpad", _("Right Control Pad"));
        add_control ("rdpad", rdpad);

        a = new ButtonControl ("a", _("A Button"));
        b = new ButtonControl ("b", _("B Button"));
        a.color = b.color = RED;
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

        set_bit (ref buttons, Hs.VirtualBoyButton.L_UP,    ldpad.get_pressed (UP));
        set_bit (ref buttons, Hs.VirtualBoyButton.L_DOWN,  ldpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.VirtualBoyButton.L_LEFT,  ldpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.VirtualBoyButton.L_RIGHT, ldpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.VirtualBoyButton.R_UP,    rdpad.get_pressed (UP));
        set_bit (ref buttons, Hs.VirtualBoyButton.R_DOWN,  rdpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.VirtualBoyButton.R_LEFT,  rdpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.VirtualBoyButton.R_RIGHT, rdpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.VirtualBoyButton.A,       a.get_pressed ());
        set_bit (ref buttons, Hs.VirtualBoyButton.B,       b.get_pressed ());
        set_bit (ref buttons, Hs.VirtualBoyButton.SELECT,  select.get_pressed ());
        set_bit (ref buttons, Hs.VirtualBoyButton.START,   start.get_pressed ());
        set_bit (ref buttons, Hs.VirtualBoyButton.L,       l.get_pressed ());
        set_bit (ref buttons, Hs.VirtualBoyButton.R,       r.get_pressed ());

        state->virtual_boy.buttons = buttons;
    }
}

internal class Highscore.VirtualBoy.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = VIRTUAL_BOY;

        add_controller_id ("virtual-boy");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "virtual-boy")
            return new Controller (platform, game, runner, player, id);

        return null;
    }
}
