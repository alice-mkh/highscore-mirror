// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SuperNes.ControllerSet : PlatformControllerSet {
    public ControllerSet (Game? game) {
        Object (game: game);
    }

    construct {
        platform = SUPER_NES;
        n_players = Hs.SUPER_NES_MAX_PLAYERS;

        var region = RegionUtils.get_current ();
        bool is_famicom = region == ASIA;

        var controller = new PlatformController (
            platform, game, "super-nes",
            is_famicom ? _("Super Famicom Controller") : _("Super NES Controller")
        );
        controller.add_sections (
            "dpad", "face-buttons", "shoulder-buttons", "menu", null
        );

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "dpad", _("Control Pad"),
            Hs.SuperNesButton.UP,
            Hs.SuperNesButton.DOWN,
            Hs.SuperNesButton.LEFT,
            Hs.SuperNesButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "face-buttons",
            "a", _("A Button"), Hs.SuperNesButton.A,
            "b", _("B Button"), Hs.SuperNesButton.B,
            "x", _("X Button"), Hs.SuperNesButton.X,
            "y", _("Y Button"), Hs.SuperNesButton.Y,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "shoulder-buttons",
            "l", _("L Button"), Hs.SuperNesButton.L,
            "r", _("R Button"), Hs.SuperNesButton.R,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "select", _("Select"), Hs.SuperNesButton.SELECT,
            "start",  _("Start"),  Hs.SuperNesButton.START,
            null
        );

        if (region == NORTH_AMERICA) {
            controller.get_control ("a").color = DARK_PURPLE;
            controller.get_control ("b").color = DARK_PURPLE;
            controller.get_control ("x").color = LIGHT_PURPLE;
            controller.get_control ("y").color = LIGHT_PURPLE;
        } else {
            controller.get_control ("a").color = RED;
            controller.get_control ("b").color = YELLOW;
            controller.get_control ("x").color = BLUE;
            controller.get_control ("y").color = GREEN;
        }

        add_controller (controller);
        default_controller = "super-nes";
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->super_nes.pad_buttons[player], button, pressed);
        });
    }
}
