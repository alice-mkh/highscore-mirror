// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.Nintendo64.PadController : Highscore.Controller {
    public PadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Nintendo 64 Controller");

        add_sections (
            "stick", "dpad", "c-buttons", "buttons",
            "shoulder-buttons", "menu", null
        );

        get_section ("c-buttons").title = _("C Buttons");

        ControlHelpers.add_stick (
            this, control_stick_moved,
            "stick", _("Control Stick")
        );
        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Control Pad"),
            Hs.Nintendo64Button.UP,
            Hs.Nintendo64Button.DOWN,
            Hs.Nintendo64Button.LEFT,
            Hs.Nintendo64Button.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "buttons",
            "a", _("A Button"), Hs.Nintendo64Button.A,
            "b", _("B Button"), Hs.Nintendo64Button.B,
            "z", _("Z Button"), Hs.Nintendo64Button.Z,
            null
        );
        ControlHelpers.add_buttons_full (
            this, set_pressed, "c-buttons",
            "c-up",    _("C (↑) Button"), _("Up"),    Hs.Nintendo64Button.C_UP,
            "c-left",  _("C (←) Button"), _("Left"),  Hs.Nintendo64Button.C_LEFT,
            "c-down",  _("C (↓) Button"), _("Down"),  Hs.Nintendo64Button.C_DOWN,
            "c-right", _("C (→) Button"), _("Right"), Hs.Nintendo64Button.C_RIGHT,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "shoulder-buttons",
            "l", _("L Button"), Hs.Nintendo64Button.L,
            "r", _("R Button"), Hs.Nintendo64Button.R,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "start", _("Start"), Hs.Nintendo64Button.START,
            null
        );

        get_control ("c-up").label_id = "c";
        get_control ("c-left").label_id = "c";
        get_control ("c-down").label_id = "c";
        get_control ("c-right").label_id = "c";

        get_control ("a").color = BLUE;
        get_control ("b").color = GREEN;
        get_control ("c-up").color = YELLOW;
        get_control ("c-left").color = YELLOW;
        get_control ("c-down").color = YELLOW;
        get_control ("c-right").color = YELLOW;
        get_control ("start").color = RED;
    }

    private void set_pressed (int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->nintendo_64.pad_buttons[player], button, pressed);
        });
    }

    private void control_stick_moved (double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            state->nintendo_64.pad_control_stick_x[player] = x;
            state->nintendo_64.pad_control_stick_y[player] = y;
        });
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
