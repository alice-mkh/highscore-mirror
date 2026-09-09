// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.SuperNes.PadController : Highscore.Controller {
    private DpadControl dpad;
    private ButtonControl a;
    private ButtonControl b;
    private ButtonControl x;
    private ButtonControl y;
    private ButtonControl l;
    private ButtonControl r;
    private ButtonControl select;
    private ButtonControl start;

    public PadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        var region = RegionUtils.get_current ();

        if (region == ASIA)
            name = _("Super Famicom Controller");
        else
            name = _("Super NES Controller");

        dpad = new DpadControl ("dpad", _("Control Pad"));
        add_control ("dpad", dpad);

        a = new ButtonControl ("a", _("A Button"));
        b = new ButtonControl ("b", _("B Button"));
        x = new ButtonControl ("x", _("X Button"));
        y = new ButtonControl ("y", _("Y Button"));

        if (region == NORTH_AMERICA) {
            a.color = b.color = DARK_PURPLE;
            x.color = y.color = LIGHT_PURPLE;
        } else {
            a.color = RED;
            b.color = YELLOW;
            x.color = BLUE;
            y.color = GREEN;
        }

        add_controls ("face-buttons", a, b, x, y, null);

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

        bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("menu"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
            }),
        });

        narrow_bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("menu"),
            }),
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
            }),
        });

        wide_left_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("shoulder-buttons", { "l" }),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("menu", { "select" }),
            }),
        });

        wide_right_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("shoulder-buttons", { "r" }),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("menu", { "start" }),
            }),
        });
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.SuperNesButton.UP,     dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.SuperNesButton.DOWN,   dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.SuperNesButton.LEFT,   dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.SuperNesButton.RIGHT,  dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.SuperNesButton.A,      a.get_pressed ());
        set_bit (ref buttons, Hs.SuperNesButton.B,      b.get_pressed ());
        set_bit (ref buttons, Hs.SuperNesButton.X,      x.get_pressed ());
        set_bit (ref buttons, Hs.SuperNesButton.Y,      y.get_pressed ());
        set_bit (ref buttons, Hs.SuperNesButton.SELECT, select.get_pressed ());
        set_bit (ref buttons, Hs.SuperNesButton.START,  start.get_pressed ());
        set_bit (ref buttons, Hs.SuperNesButton.L,      l.get_pressed ());
        set_bit (ref buttons, Hs.SuperNesButton.R,      r.get_pressed ());

        state->super_nes.pad_buttons[player] = buttons;
    }
}

public class Highscore.SuperNes.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = SUPER_NES;
        n_players = Hs.SUPER_NES_MAX_PLAYERS;

        add_controller_id ("super-nes");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "super-nes")
            return new PadController (platform, game, runner, player, id);

        return null;
    }
}
