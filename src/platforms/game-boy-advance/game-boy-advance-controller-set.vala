// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoyAdvance.ControllerSet : PlatformControllerSet {
    public ControllerSet (Game? game, Region region) {
        Object (game: game, region: region);
    }

    construct {
        platform = GAME_BOY_ADVANCE;

        var controller = new PlatformController (
            game, "game-boy-advance", _("Game Boy Advance")
        );
        controller.add_sections (
            "dpad", "face-buttons", "shoulder-buttons", "menu", null
        );

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "dpad", _("Control Pad"),
            Hs.GameBoyAdvanceButton.UP,
            Hs.GameBoyAdvanceButton.DOWN,
            Hs.GameBoyAdvanceButton.LEFT,
            Hs.GameBoyAdvanceButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "face-buttons",
            "a", _("A Button"), Hs.GameBoyAdvanceButton.A,
            "b", _("B Button"), Hs.GameBoyAdvanceButton.B,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "shoulder-buttons",
            "l", _("L Button"), Hs.GameBoyAdvanceButton.L,
            "r", _("R Button"), Hs.GameBoyAdvanceButton.R,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "select", _("Select"), Hs.GameBoyAdvanceButton.SELECT,
            "start",  _("Start"),  Hs.GameBoyAdvanceButton.START,
            null
        );

        add_controller (controller);
        default_controller = "game-boy-advance";
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->game_boy_advance.buttons, button, pressed);
        });
    }
}
