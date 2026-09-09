// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.Nintendo64.PadController : Highscore.Controller {
    private StickControl stick;
    private DpadControl dpad;
    private ButtonControl a;
    private ButtonControl b;
    private ButtonControl c_up;
    private ButtonControl c_down;
    private ButtonControl c_left;
    private ButtonControl c_right;
    private ButtonControl l;
    private ButtonControl r;
    private ButtonControl z;
    private ButtonControl start;

    public PadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Nintendo 64 Controller");

        stick = new StickControl ("stick", _("Control Stick"));
        add_control ("stick", stick);

        dpad = new DpadControl ("dpad", _("Control Pad"));
        add_control ("dpad", dpad);

        c_up    = new ButtonControl ("c-up",    _("C (↑) Button"), _("Up"));
        c_down  = new ButtonControl ("c-down",  _("C (↓) Button"), _("Down"));
        c_left  = new ButtonControl ("c-left",  _("C (←) Button"), _("Left"));
        c_right = new ButtonControl ("c-right", _("C (→) Button"), _("Right"));
        add_controls ("c-buttons", c_up, c_left, c_down, c_right, null);

        c_up.color = c_down.color = c_left.color = c_right.color = YELLOW;
        c_up.label_id = c_down.label_id = c_left.label_id = c_right.label_id = "c";

        get_section ("c-buttons").title = _("C Buttons");

        a = new ButtonControl ("a", _("A Button"));
        a.color = BLUE;
        b = new ButtonControl ("b", _("B Button"));
        b.color = GREEN;
        z = new ButtonControl ("z", _("Z Button"));
        add_controls ("buttons", a, b, z, null);

        l = new ButtonControl ("l", _("L Button"));
        r = new ButtonControl ("r", _("R Button"));
        add_controls ("shoulder-buttons", l, r, null);

        start = new ButtonControl ("start", _("Start"));
        add_control ("menu", start);

        start.color = RED;

        top_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("shoulder-buttons", { "l" }),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("menu"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("shoulder-buttons", { "r" }),
            }),
        });

        left_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("stick"),
            }),
        });

        right_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Spacing (2),
                new ControllerLayout.Section ("c-buttons"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("buttons", { "a", "b" }),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("buttons", { "z" }),
            }),
        });
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.Nintendo64Button.UP,      dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.Nintendo64Button.DOWN,    dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.Nintendo64Button.LEFT,    dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.Nintendo64Button.RIGHT,   dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.Nintendo64Button.A,       a.get_pressed ());
        set_bit (ref buttons, Hs.Nintendo64Button.B,       b.get_pressed ());
        set_bit (ref buttons, Hs.Nintendo64Button.C_UP,    c_up.get_pressed ());
        set_bit (ref buttons, Hs.Nintendo64Button.C_DOWN,  c_down.get_pressed ());
        set_bit (ref buttons, Hs.Nintendo64Button.C_LEFT,  c_left.get_pressed ());
        set_bit (ref buttons, Hs.Nintendo64Button.C_RIGHT, c_right.get_pressed ());
        set_bit (ref buttons, Hs.Nintendo64Button.L,       l.get_pressed ());
        set_bit (ref buttons, Hs.Nintendo64Button.R,       r.get_pressed ());
        set_bit (ref buttons, Hs.Nintendo64Button.Z,       z.get_pressed ());
        set_bit (ref buttons, Hs.Nintendo64Button.START,   start.get_pressed ());

        state->nintendo_64.pad_buttons[player] = buttons;
        state->nintendo_64.pad_control_stick_x[player] = stick.get_x ();
        state->nintendo_64.pad_control_stick_y[player] = stick.get_y ();
    }
}

public class Highscore.Nintendo64.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = NINTENDO_64;
        n_players = Hs.NINTENDO_64_MAX_PLAYERS;

        add_controller_id ("nintendo-64");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "nintendo-64")
            return new PadController (platform, game, runner, player, id);

        return null;
    }
}
