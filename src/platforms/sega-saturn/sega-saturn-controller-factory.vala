// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.SegaSaturn.PadController : Highscore.Controller {
    public PadController (Hs.Platform platform, Game? game, string id) {
        Object (platform: platform, game: game, id: id);
    }

    construct {
        name = _("Control Pad");

        add_sections (
            "dpad", "face-buttons", "shoulder-buttons", "menu", null
        );

        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Directional Button"),
            Hs.SegaSaturnButton.UP,
            Hs.SegaSaturnButton.DOWN,
            Hs.SegaSaturnButton.LEFT,
            Hs.SegaSaturnButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "a", _("Button A"), Hs.SegaSaturnButton.A,
            "b", _("Button B"), Hs.SegaSaturnButton.B,
            "c", _("Button C"), Hs.SegaSaturnButton.C,
            "x", _("Button X"), Hs.SegaSaturnButton.X,
            "y", _("Button Y"), Hs.SegaSaturnButton.Y,
            "z", _("Button Z"), Hs.SegaSaturnButton.Z,
            null
        );
        ControlHelpers.add_buttons (
            this, shoulder_set_pressed, "shoulder-buttons",
            "l", _("Button L"), Hs.SegaSaturnButton.L,
            "r", _("Button R"), Hs.SegaSaturnButton.R,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "start", _("Start Button"), Hs.SegaSaturnButton.START,
            null
        );

        var dpad = get_control ("dpad") as DpadControl;
        dpad.behavior = LOOSE;

        var region = RegionUtils.get_current ();
        if (region == ASIA) {
            get_control ("a").color = GREEN;
            get_control ("b").color = YELLOW;
            get_control ("c").color = BLUE;
            get_control ("l").color = MAGENTA;
            get_control ("r").color = MAGENTA;
            get_control ("start").color = MAGENTA;
        }
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->saturn.pad_buttons[player], button, pressed);
        });
    }

    private static void shoulder_set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->saturn.pad_buttons[player], button, pressed);

            // 3D Control Pad in digital mode still needs triggers
            if (button == Hs.SegaSaturnButton.L)
                state->saturn.pad_left_trigger[player] = (pressed ? 1.0 : 0.0);
            else if (button == Hs.SegaSaturnButton.R)
                state->saturn.pad_right_trigger[player] = (pressed ? 1.0 : 0.0);
        });
    }
}

private class Highscore.SegaSaturn.ThreeDPadController : Highscore.Controller {
    public ThreeDPadController (Hs.Platform platform, Game? game, string id) {
        Object (platform: platform, game: game, id: id);
    }

    construct {
        name = _("3D Control Pad");
        icon_name = "platform-sega-saturn-3d-pad-symbolic";

        add_sections (
            "stick", "dpad", "face-buttons", "triggers", "menu", null
        );

        ControlHelpers.add_stick (
            this, stick_moved,
            "stick", _("3D Directional Pad")
        );
        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Directional Pad"),
            Hs.SegaSaturnButton.UP,
            Hs.SegaSaturnButton.DOWN,
            Hs.SegaSaturnButton.LEFT,
            Hs.SegaSaturnButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "a", _("Button A"), Hs.SegaSaturnButton.A,
            "b", _("Button B"), Hs.SegaSaturnButton.B,
            "c", _("Button C"), Hs.SegaSaturnButton.C,
            "x", _("Button X"), Hs.SegaSaturnButton.X,
            "y", _("Button Y"), Hs.SegaSaturnButton.Y,
            "z", _("Button Z"), Hs.SegaSaturnButton.Z,
            null
        );

        var l_trigger = new TriggerControl ("l", _("Left Trigger"));
        l_trigger.moved.connect (l_trigger_moved_cb);
        add_control ("triggers", l_trigger);

        var r_trigger = new TriggerControl ("r", _("Right Trigger"));
        r_trigger.moved.connect (r_trigger_moved_cb);
        add_control ("triggers", r_trigger);

        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "start", _("Start Button"), Hs.SegaSaturnButton.START,
            null
        );

        var dpad = get_control ("dpad") as DpadControl;
        dpad.behavior = LOOSE;

        var region = RegionUtils.get_current ();
        if (region == ASIA) {
            get_control ("a").color = GREEN;
            get_control ("b").color = YELLOW;
            get_control ("c").color = BLUE;
            get_control ("l").color = MAGENTA;
            get_control ("r").color = MAGENTA;
            get_control ("start").color = MAGENTA;
        }
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->saturn.pad_buttons[player], button, pressed);
        });
    }

    private static void stick_moved (Runner runner, uint player, double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            state->saturn.pad_stick_x[player] = x;
            state->saturn.pad_stick_y[player] = y;
        });
    }

    private static void l_trigger_moved_cb (Runner runner, uint player, double pressure) {
        runner.input_buffer.modify_input_state (state => {
            state->saturn.pad_left_trigger[player] = pressure;
        });
    }

    private static void r_trigger_moved_cb (Runner runner, uint player, double pressure) {
        runner.input_buffer.modify_input_state (state => {
            state->saturn.pad_right_trigger[player] = pressure;
        });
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

    protected override Highscore.Controller? create_controller (string id) {
        if (id == "sega-saturn")
            return new PadController (platform, game, id);

        if (id == "sega-saturn-3d-pad")
            return new ThreeDPadController (platform, game, id);

        return null;
    }
}
