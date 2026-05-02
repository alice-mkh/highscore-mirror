// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Nintendo64.ControllerSet : PlatformControllerSet {
    public ControllerSet (Game? game, Region region) {
        Object (game: game, region: region);
    }

    construct {
        platform = NINTENDO_64;
        n_players = Hs.NINTENDO_64_MAX_PLAYERS;

        var controller = new PlatformController (
            game, "nintendo-64", _("Nintendo 64 Controller")
        );
        controller.add_sections (
            "stick", "dpad", "c-buttons", "buttons",
            "shoulder-buttons", "menu", null
        );

        controller.get_section ("c-buttons").title = _("C Buttons");

        ControlHelpers.add_stick (
            controller, control_stick_moved,
            "stick", _("Control Stick")
        );
        ControlHelpers.add_dpad (
            controller, set_pressed,
            "dpad", _("Control Pad"),
            Hs.Nintendo64Button.UP,
            Hs.Nintendo64Button.DOWN,
            Hs.Nintendo64Button.LEFT,
            Hs.Nintendo64Button.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "buttons",
            "a", _("A Button"), Hs.Nintendo64Button.A,
            "b", _("B Button"), Hs.Nintendo64Button.B,
            "z", _("Z Button"), Hs.Nintendo64Button.Z,
            null
        );
        ControlHelpers.add_buttons_full (
            controller, set_pressed, "c-buttons",
            "c-up",    _("C (↑) Button"), _("Up"),    Hs.Nintendo64Button.C_UP,
            "c-left",  _("C (←) Button"), _("Left"),  Hs.Nintendo64Button.C_LEFT,
            "c-down",  _("C (↓) Button"), _("Down"),  Hs.Nintendo64Button.C_DOWN,
            "c-right", _("C (→) Button"), _("Right"), Hs.Nintendo64Button.C_RIGHT,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "shoulder-buttons",
            "l", _("L Button"), Hs.Nintendo64Button.L,
            "r", _("R Button"), Hs.Nintendo64Button.R,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "start", _("Start"), Hs.Nintendo64Button.START,
            null
        );

        controller.get_control ("c-up").label_id = "c";
        controller.get_control ("c-left").label_id = "c";
        controller.get_control ("c-down").label_id = "c";
        controller.get_control ("c-right").label_id = "c";

        controller.get_control ("a").color = BLUE;
        controller.get_control ("b").color = GREEN;
        controller.get_control ("c-up").color = YELLOW;
        controller.get_control ("c-left").color = YELLOW;
        controller.get_control ("c-down").color = YELLOW;
        controller.get_control ("c-right").color = YELLOW;
        controller.get_control ("start").color = RED;

        add_controller (controller);
        default_controller = "nintendo-64";
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->nintendo_64.pad_buttons[player], button, pressed);
        });
    }

    private static void control_stick_moved (Runner runner, uint player, double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            state->nintendo_64.pad_control_stick_x[player] = x;
            state->nintendo_64.pad_control_stick_y[player] = y;
        });
    }
}
