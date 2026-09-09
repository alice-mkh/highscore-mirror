// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.SegaSaturn.PadController : Highscore.Controller {
    private DpadControl dpad;
    private ButtonControl a;
    private ButtonControl b;
    private ButtonControl c;
    private ButtonControl x;
    private ButtonControl y;
    private ButtonControl z;
    private ButtonControl l;
    private ButtonControl r;
    private ButtonControl start;

    public PadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Control Pad");

        dpad = new DpadControl ("dpad", _("Directional Button"));
        dpad.behavior = LOOSE;
        add_control ("dpad", dpad);

        a = new ButtonControl ("a", _("Button A"));
        b = new ButtonControl ("b", _("Button B"));
        c = new ButtonControl ("c", _("Button C"));
        x = new ButtonControl ("x", _("Button X"));
        y = new ButtonControl ("y", _("Button Y"));
        z = new ButtonControl ("z", _("Button Z"));
        add_controls ("face-buttons", a, b, c, x, y, z, null);

        l = new ButtonControl ("l", _("Button L"));
        r = new ButtonControl ("r", _("Button R"));
        add_controls ("shoulder-buttons", l, r, null);

        start = new ButtonControl ("start", _("Start Button"));
        add_control ("menu", start);

        if (RegionUtils.get_current () == ASIA) {
            a.color = GREEN;
            b.color = YELLOW;
            c.color = BLUE;
            l.color = r.color = start.color = MAGENTA;
        }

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
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.SegaSaturnButton.UP,    dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.SegaSaturnButton.DOWN,  dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.SegaSaturnButton.LEFT,  dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.SegaSaturnButton.RIGHT, dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.SegaSaturnButton.A,     a.get_pressed ());
        set_bit (ref buttons, Hs.SegaSaturnButton.B,     b.get_pressed ());
        set_bit (ref buttons, Hs.SegaSaturnButton.C,     c.get_pressed ());
        set_bit (ref buttons, Hs.SegaSaturnButton.X,     x.get_pressed ());
        set_bit (ref buttons, Hs.SegaSaturnButton.Y,     y.get_pressed ());
        set_bit (ref buttons, Hs.SegaSaturnButton.Z,     z.get_pressed ());
        set_bit (ref buttons, Hs.SegaSaturnButton.L,     l.get_pressed ());
        set_bit (ref buttons, Hs.SegaSaturnButton.R,     r.get_pressed ());
        set_bit (ref buttons, Hs.SegaSaturnButton.START, start.get_pressed ());

        state->saturn.pad_buttons[player] = buttons;

        // 3D Control Pad in digital mode still needs triggers
        state->saturn.pad_left_trigger[player]  = l.get_pressed () ? 1 : 0;
        state->saturn.pad_right_trigger[player] = r.get_pressed () ? 1 : 0;
    }
}

private class Highscore.SegaSaturn.ThreeDPadController : Highscore.Controller {
    private StickControl stick;
    private DpadControl dpad;
    private ButtonControl a;
    private ButtonControl b;
    private ButtonControl c;
    private ButtonControl x;
    private ButtonControl y;
    private ButtonControl z;
    private TriggerControl l;
    private TriggerControl r;
    private ButtonControl start;

    public ThreeDPadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("3D Control Pad");
        icon_name = "platform-sega-saturn-3d-pad-symbolic";

        stick = new StickControl ("stick", _("3D Directional Pad"));
        add_control ("stick", stick);

        dpad = new DpadControl ("dpad", _("Directional Pad"));
        dpad.behavior = LOOSE;
        add_control ("dpad", dpad);

        a = new ButtonControl ("a", _("Button A"));
        b = new ButtonControl ("b", _("Button B"));
        c = new ButtonControl ("c", _("Button C"));
        x = new ButtonControl ("x", _("Button X"));
        y = new ButtonControl ("y", _("Button Y"));
        z = new ButtonControl ("z", _("Button Z"));
        add_controls ("face-buttons", a, b, c, x, y, z, null);

        l = new TriggerControl ("l", _("Left Trigger"));
        r = new TriggerControl ("r", _("Right Trigger"));
        add_controls ("triggers", l, r, null);

        start = new ButtonControl ("start", _("Start Button"));
        add_control ("menu", start);

        if (RegionUtils.get_current () == ASIA) {
            a.color = GREEN;
            b.color = YELLOW;
            c.color = BLUE;
            l.color = r.color = start.color = MAGENTA;
        }
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.SegaSaturnButton.UP,    dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.SegaSaturnButton.DOWN,  dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.SegaSaturnButton.LEFT,  dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.SegaSaturnButton.RIGHT, dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.SegaSaturnButton.A,     a.get_pressed ());
        set_bit (ref buttons, Hs.SegaSaturnButton.B,     b.get_pressed ());
        set_bit (ref buttons, Hs.SegaSaturnButton.C,     c.get_pressed ());
        set_bit (ref buttons, Hs.SegaSaturnButton.X,     x.get_pressed ());
        set_bit (ref buttons, Hs.SegaSaturnButton.Y,     y.get_pressed ());
        set_bit (ref buttons, Hs.SegaSaturnButton.Z,     z.get_pressed ());
        set_bit (ref buttons, Hs.SegaSaturnButton.START, start.get_pressed ());

        state->saturn.pad_buttons[player] = buttons;

        state->saturn.pad_stick_x[player] = stick.get_x ();
        state->saturn.pad_stick_y[player] = stick.get_y ();

        // 3D Control Pad in digital mode still needs triggers
        state->saturn.pad_left_trigger[player]  = l.get_pressure ();
        state->saturn.pad_right_trigger[player] = r.get_pressure ();
    }
}

public class Highscore.SegaSaturn.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = SEGA_SATURN;
        n_players = Hs.SEGA_SATURN_MAX_PLAYERS;

        add_controller_id ("sega-saturn");
        add_controller_id ("sega-saturn-3d-pad");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "sega-saturn")
            return new PadController (platform, game, runner, player, id);

        if (id == "sega-saturn-3d-pad")
            return new ThreeDPadController (platform, game, runner, player, id);

        return null;
    }
}
