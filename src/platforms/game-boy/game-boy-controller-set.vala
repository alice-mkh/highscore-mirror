// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoy.ControllerSet : PlatformControllerSet {
    public ControllerSet (Game? game, Region region) {
        Object (game: game, region: region);
    }

    construct {
        platform = GAME_BOY;

        var controller = new PlatformController (
            game, "game-boy", _("Game Boy")
        );
        controller.add_sections ("dpad", "face-buttons", "menu", null);

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "dpad", _("Control Pad"),
            Hs.GameBoyButton.UP,
            Hs.GameBoyButton.DOWN,
            Hs.GameBoyButton.LEFT,
            Hs.GameBoyButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "face-buttons",
            "a", _("A Button"), Hs.GameBoyButton.A,
            "b", _("B Button"), Hs.GameBoyButton.B,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "select", _("Select"), Hs.GameBoyButton.SELECT,
            "start",  _("Start"),  Hs.GameBoyButton.START,
            null
        );

        add_controller (controller);
        default_controller = "game-boy";
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->game_boy.buttons, button, pressed);
        });
    }
}
