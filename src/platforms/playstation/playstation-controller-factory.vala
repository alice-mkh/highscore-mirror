// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.PlayStation.PadController : Highscore.Controller {
    public PadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("PlayStation Controller");

        add_sections (
            "dpad", "face-buttons", "shoulder-buttons", "menu", null
        );

        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Directional Buttons"),
            Hs.PlayStationButton.UP,
            Hs.PlayStationButton.DOWN,
            Hs.PlayStationButton.LEFT,
            Hs.PlayStationButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            // Translators: @PS_TRIANGLE@ will be shown as an icon, don't change it
            "triangle", _("@PS_TRIANGLE@ Button"), Hs.PlayStationButton.TRIANGLE,
            // Translators: @PS_CIRCLE@ will be shown as an icon, don't change it
            "circle",   _("@PS_CIRCLE@ Button"),   Hs.PlayStationButton.CIRCLE,
            // Translators: @PS_X@ will be shown as an icon, don't change it
            "x",        _("@PS_X@ Button"),        Hs.PlayStationButton.CROSS,
            // Translators: @PS_SQUARE@ will be shown as an icon, don't change it
            "square",   _("@PS_SQUARE@ Button"),   Hs.PlayStationButton.SQUARE,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "shoulder-buttons",
            "l1", _("L1 Button"), Hs.PlayStationButton.L1,
            "l2", _("L2 Button"), Hs.PlayStationButton.L2,
            "r1", _("R1 Button"), Hs.PlayStationButton.R1,
            "r2", _("R2 Button"), Hs.PlayStationButton.R2,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "select", _("Select Button"), Hs.PlayStationButton.SELECT,
            "start",  _("Start Button"),  Hs.PlayStationButton.START,
            null
        );

        get_control ("l1").label_id = "l";
        get_control ("l2").label_id = "l";
        get_control ("r1").label_id = "r";
        get_control ("r2").label_id = "r";
    }

    private void set_pressed (int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->psx.pad_buttons[player], button, pressed);
        });
    }
}

private class Highscore.PlayStation.DualShockController : Highscore.Controller {
    public DualShockController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("DualShock");
        icon_name = "platform-playstation-dualshock-symbolic";

        add_sections (
            "left-stick", "right-stick", "dpad",
            "face-buttons", "shoulder-buttons", "menu", null
        );

        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Directional Buttons"),
            Hs.PlayStationButton.UP,
            Hs.PlayStationButton.DOWN,
            Hs.PlayStationButton.LEFT,
            Hs.PlayStationButton.RIGHT
        );
        ControlHelpers.add_stick_with_button (
            this, left_stick_moved, set_pressed,
            "left-stick", _("Left Stick"),
            "l3", _("L3 Button"), Hs.PlayStationButton.L3
        );
        ControlHelpers.add_stick_with_button (
            this, right_stick_moved, set_pressed,
            "right-stick", _("Right Stick"),
            "r3", _("R3 Button"), Hs.PlayStationButton.R3
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            // Translators: @PS_TRIANGLE@ will be shown as an icon, don't change it
            "triangle", _("@PS_TRIANGLE@ Button"), Hs.PlayStationButton.TRIANGLE,
            // Translators: @PS_CIRCLE@ will be shown as an icon, don't change it
            "circle",   _("@PS_CIRCLE@ Button"),   Hs.PlayStationButton.CIRCLE,
            // Translators: @PS_X@ will be shown as an icon, don't change it
            "x",        _("@PS_X@ Button"),        Hs.PlayStationButton.CROSS,
            // Translators: @PS_SQUARE@ will be shown as an icon, don't change it
            "square",   _("@PS_SQUARE@ Button"),   Hs.PlayStationButton.SQUARE,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "shoulder-buttons",
            "l1", _("L1 Button"), Hs.PlayStationButton.L1,
            "l2", _("L2 Button"), Hs.PlayStationButton.L2,
            "r1", _("R1 Button"), Hs.PlayStationButton.R1,
            "r2", _("R2 Button"), Hs.PlayStationButton.R2,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "select", _("Select Button"), Hs.PlayStationButton.SELECT,
            "start",  _("Start Button"),  Hs.PlayStationButton.START,
            null
        );

        get_control ("l1").label_id = "l";
        get_control ("l2").label_id = "l";
        get_control ("r1").label_id = "r";
        get_control ("r2").label_id = "r";
    }

    private void set_pressed (int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->psx.pad_buttons[player], button, pressed);
        });
    }

    private void left_stick_moved (double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            var stick_index = (player * Hs.PLAYSTATION_N_STICKS) + Hs.PlayStationStick.LEFT;
            state->psx.pad_sticks_x[stick_index] = x;
            state->psx.pad_sticks_y[stick_index] = y;
        });
    }

    private void right_stick_moved (double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            var stick_index = (player * Hs.PLAYSTATION_N_STICKS) + Hs.PlayStationStick.RIGHT;
            state->psx.pad_sticks_x[stick_index] = x;
            state->psx.pad_sticks_y[stick_index] = y;
        });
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
