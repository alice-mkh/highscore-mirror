// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlayStation.Controls : PlatformControls {
    construct {
        platform = PLAYSTATION;
        n_players = Hs.PLAYSTATION_MAX_PLAYERS;

        var controller = new PlatformController ("playstation", _("PlayStation Controller"));
        controller.add_sections (
            "dpad", "face-buttons", "shoulder-buttons", "menu", null
        );

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "dpad", _("Directional Buttons"),
            Hs.PlayStationButton.UP,
            Hs.PlayStationButton.DOWN,
            Hs.PlayStationButton.LEFT,
            Hs.PlayStationButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "face-buttons",
            // Translators: @PS_TRIANGLE@ will be shown as an icon, don't change it
            "triangle", _("@PS_TRIANGLE@ Button"), Hs.PlayStationButton.TRIANGLE,
            // Translators: @PS_SQUARE@ will be shown as an icon, don't change it
            "square",   _("@PS_SQUARE@ Button"),   Hs.PlayStationButton.SQUARE,
            // Translators: @PS_CIRCLE@ will be shown as an icon, don't change it
            "circle",   _("@PS_CIRCLE@ Button"),   Hs.PlayStationButton.CIRCLE,
            // Translators: @PS_X@ will be shown as an icon, don't change it
            "x",        _("@PS_X@ Button"),        Hs.PlayStationButton.CROSS,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "shoulder-buttons",
            "l1", _("L1 Button"), Hs.PlayStationButton.L1,
            "l2", _("L2 Button"), Hs.PlayStationButton.L2,
            "r1", _("R1 Button"), Hs.PlayStationButton.R1,
            "r2", _("R2 Button"), Hs.PlayStationButton.R2,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "select", _("Select Button"), Hs.PlayStationButton.SELECT,
            "start",  _("Start Button"),  Hs.PlayStationButton.START,
            null
        );

        add_controller (controller);

        controller = new PlatformController (
            "playstation-dualshock",
            _("DualShock"),
            "platform-playstation-dualshock-symbolic"
        );
        controller.add_sections (
            "left-stick", "face-buttons", "dpad", "right-stick",
            "shoulder-buttons", "stick-buttons", "menu", null
        );

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "dpad", _("Directional Buttons"),
            Hs.PlayStationButton.UP,
            Hs.PlayStationButton.DOWN,
            Hs.PlayStationButton.LEFT,
            Hs.PlayStationButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "face-buttons",
            // Translators: @PS_TRIANGLE@ will be shown as an icon, don't change it
            "triangle", _("@PS_TRIANGLE@ Button"), Hs.PlayStationButton.TRIANGLE,
            // Translators: @PS_SQUARE@ will be shown as an icon, don't change it
            "square",   _("@PS_SQUARE@ Button"),   Hs.PlayStationButton.SQUARE,
            // Translators: @PS_CIRCLE@ will be shown as an icon, don't change it
            "circle",   _("@PS_CIRCLE@ Button"),   Hs.PlayStationButton.CIRCLE,
            // Translators: @PS_X@ will be shown as an icon, don't change it
            "x",        _("@PS_X@ Button"),        Hs.PlayStationButton.CROSS,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "shoulder-buttons",
            "l1", _("L1 Button"), Hs.PlayStationButton.L1,
            "l2", _("L2 Button"), Hs.PlayStationButton.L2,
            "r1", _("R1 Button"), Hs.PlayStationButton.R1,
            "r2", _("R2 Button"), Hs.PlayStationButton.R2,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "select", _("Select Button"), Hs.PlayStationButton.SELECT,
            "start",  _("Start Button"),  Hs.PlayStationButton.START,
            null
        );

        var left_stick = new StickControl ("left-stick", _("Left Stick"));
        left_stick.moved.connect (left_stick_moved_cb);
        controller.add_control ("left-stick", left_stick);
        var right_stick = new StickControl ("right-stick", _("Right Stick"));
        right_stick.moved.connect (right_stick_moved_cb);
        controller.add_control ("right-stick", right_stick);

        ControlHelpers.add_buttons (
            controller, set_pressed, "stick-buttons",
            "l3", _("L3 Button"), Hs.PlayStationButton.L3,
            "r3", _("R3 Button"), Hs.PlayStationButton.R3,
            null
        );

        add_controller (controller);

        default_controller = "playstation";
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->psx.pad_buttons[player], button, pressed);
        });
    }

    private static void left_stick_moved_cb (Runner runner, uint player, double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            var stick_index = (player * Hs.PLAYSTATION_N_STICKS) + Hs.PlayStationStick.LEFT;
            state->psx.pad_sticks_x[stick_index] = x;
            state->psx.pad_sticks_y[stick_index] = y;
        });
    }

    private static void right_stick_moved_cb (Runner runner, uint player, double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            var stick_index = (player * Hs.PLAYSTATION_N_STICKS) + Hs.PlayStationStick.RIGHT;
            state->psx.pad_sticks_x[stick_index] = x;
            state->psx.pad_sticks_y[stick_index] = y;
        });
    }
}
