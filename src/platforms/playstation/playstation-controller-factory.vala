// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.PlayStation.PadController : Highscore.Controller {
    private DpadControl dpad;
    private ButtonControl triangle;
    private ButtonControl circle;
    private ButtonControl x;
    private ButtonControl square;
    private ButtonControl l1;
    private ButtonControl l2;
    private ButtonControl r1;
    private ButtonControl r2;
    private ButtonControl select;
    private ButtonControl start;

    public PadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("PlayStation Controller");

        dpad = new DpadControl ("dpad", _("Directional Buttons"));
        add_control ("dpad", dpad);

        // Translators: @PS_TRIANGLE@ will be shown as an icon, don't change it
        triangle = new ButtonControl ("triangle", _("@PS_TRIANGLE@ Button"));
        // Translators: @PS_CIRCLE@ will be shown as an icon, don't change it
        circle   = new ButtonControl ("circle",   _("@PS_CIRCLE@ Button"));
        // Translators: @PS_X@ will be shown as an icon, don't change it
        x        = new ButtonControl ("x",        _("@PS_X@ Button"));
        // Translators: @PS_SQUARE@ will be shown as an icon, don't change it
        square   = new ButtonControl ("square",   _("@PS_SQUARE@ Button"));
        add_controls ("face-buttons", triangle, circle, x, square, null);

        l1 = new ButtonControl ("l1", _("L1 Button"));
        l2 = new ButtonControl ("l2", _("L2 Button"));
        r1 = new ButtonControl ("r1", _("R1 Button"));
        r2 = new ButtonControl ("r2", _("R2 Button"));
        add_controls ("shoulder-buttons", l1, l2, r1, r2, null);

        l1.label_id = l2.label_id = "l";
        r1.label_id = r2.label_id = "r";

        select = new ButtonControl ("select", _("Select Button"));
        start  = new ButtonControl ("start",  _("Start Button"));
        add_controls ("menu", select, start, null);

        top_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("shoulder-buttons", { "l2", "l1" }),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("shoulder-buttons", { "r2", "r1" }),
            }),
        });

        bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("menu"),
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

        vertical_bottom_layout = new ControllerLayout ({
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

/*
        left_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("shoulder-buttons", { "l2", "l1" }),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("menu", { "select" }),
            }),
        });

        right_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("shoulder-buttons", { "r2", "r1" }),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("menu", { "start" }),
            }),
        });
*/
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.PlayStationButton.UP,       dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.PlayStationButton.DOWN,     dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.PlayStationButton.LEFT,     dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.PlayStationButton.RIGHT,    dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.PlayStationButton.TRIANGLE, triangle.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.SQUARE,   square.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.CIRCLE,   circle.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.CROSS,    x.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.L1,       l1.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.L2,       l2.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.R1,       r1.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.R2,       r2.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.SELECT,   select.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.START,    start.get_pressed ());

        state->psx.pad_buttons[player] = buttons;
    }
}

private class Highscore.PlayStation.DualShockController : Highscore.Controller {
    private StickControl left_stick;
    private StickControl right_stick;
    private DpadControl dpad;
    private ButtonControl triangle;
    private ButtonControl circle;
    private ButtonControl x;
    private ButtonControl square;
    private ButtonControl l1;
    private ButtonControl l2;
    private ButtonControl l3;
    private ButtonControl r1;
    private ButtonControl r2;
    private ButtonControl r3;
    private ButtonControl select;
    private ButtonControl start;

    public DualShockController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("DualShock");
        icon_name = "platform-playstation-dualshock-symbolic";

        left_stick = new StickControl ("left-stick", _("Left Stick"));
        l3 = new ButtonControl ("l3", _("L3 Button"));
        left_stick.associated_button = l3;
        l3.associated_stick = left_stick;
        add_controls ("left-stick", left_stick, l3, null);

        right_stick = new StickControl ("right-stick", _("Right Stick"));
        r3 = new ButtonControl ("r3", _("R3 Button"));
        right_stick.associated_button = r3;
        r3.associated_stick = right_stick;
        add_controls ("right-stick", right_stick, r3, null);

        dpad = new DpadControl ("dpad", _("Directional Buttons"));
        add_control ("dpad", dpad);

        // Translators: @PS_TRIANGLE@ will be shown as an icon, don't change it
        triangle = new ButtonControl ("triangle", _("@PS_TRIANGLE@ Button"));
        // Translators: @PS_CIRCLE@ will be shown as an icon, don't change it
        circle   = new ButtonControl ("circle",   _("@PS_CIRCLE@ Button"));
        // Translators: @PS_X@ will be shown as an icon, don't change it
        x        = new ButtonControl ("x",        _("@PS_X@ Button"));
        // Translators: @PS_SQUARE@ will be shown as an icon, don't change it
        square   = new ButtonControl ("square",   _("@PS_SQUARE@ Button"));
        add_controls ("face-buttons", triangle, circle, x, square, null);

        l1 = new ButtonControl ("l1", _("L1 Button"));
        l2 = new ButtonControl ("l2", _("L2 Button"));
        r1 = new ButtonControl ("r1", _("R1 Button"));
        r2 = new ButtonControl ("r2", _("R2 Button"));
        add_controls ("shoulder-buttons", l1, l2, r1, r2, null);

        l1.label_id = l2.label_id = "l";
        r1.label_id = r2.label_id = "r";

        select = new ButtonControl ("select", _("Select Button"));
        start  = new ButtonControl ("start",  _("Start Button"));
        add_controls ("menu", select, start, null);

        top_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("shoulder-buttons", { "l2", "l1" }),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("shoulder-buttons", { "r2", "r1" }),
            }),
        });

        bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("menu"),
            }),
        });

        left_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Spacing (2),
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (2),
                new ControllerLayout.Section ("left-stick"),
            }),
        });

        right_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Spacing (2),
                new ControllerLayout.Section ("face-buttons"),
                new ControllerLayout.Spacing (2),
                new ControllerLayout.Section ("right-stick"),
            }),
        });

        vertical_top_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("shoulder-buttons", { "l2", "l1" }),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("menu"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("shoulder-buttons", { "r2", "r1" }),
            }),
        });

        vertical_bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("left-stick"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("right-stick"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
            }),
        });

        narrow_top_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("menu"),
            }),
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("shoulder-buttons", { "l2", "l1" }),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("shoulder-buttons", { "r2", "r1" }),
            }),
        });

        narrow_bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
            }),
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("left-stick"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("right-stick"),
            }),
        });
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.PlayStationButton.UP,       dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.PlayStationButton.DOWN,     dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.PlayStationButton.LEFT,     dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.PlayStationButton.RIGHT,    dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.PlayStationButton.TRIANGLE, triangle.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.SQUARE,   square.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.CIRCLE,   circle.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.CROSS,    x.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.L1,       l1.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.L2,       l2.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.L3,       l3.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.R1,       r1.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.R2,       r2.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.R3,       r3.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.SELECT,   select.get_pressed ());
        set_bit (ref buttons, Hs.PlayStationButton.START,    start.get_pressed ());

        state->psx.pad_buttons[player] = buttons;

        state->psx.pad_sticks_x[Hs.PlayStationStick.LEFT]  = left_stick.get_x ();
        state->psx.pad_sticks_y[Hs.PlayStationStick.LEFT]  = left_stick.get_y ();

        state->psx.pad_sticks_x[Hs.PlayStationStick.RIGHT] = right_stick.get_x ();
        state->psx.pad_sticks_y[Hs.PlayStationStick.RIGHT] = right_stick.get_y ();
    }
}

public class Highscore.PlayStation.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = PLAYSTATION;
        n_players = Hs.PLAYSTATION_MAX_PLAYERS;

        add_controller_id ("playstation");
        add_controller_id ("playstation-dualshock");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "playstation")
            return new PadController (platform, game, runner, player, id);

        if (id == "playstation-dualshock")
            return new DualShockController (platform, game, runner, player, id);

        return null;
    }
}
