// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.GameBoy.Controller : Highscore.Controller {
    public Controller (Hs.Platform platform, Game? game, string id) {
        Object (platform: platform, game: game, id: id);
    }

    construct {
        name = _("Game Boy");

        add_sections ("dpad", "face-buttons", "menu", null);

        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Control Pad"),
            Hs.GameBoyButton.UP,
            Hs.GameBoyButton.DOWN,
            Hs.GameBoyButton.LEFT,
            Hs.GameBoyButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "a", _("A Button"), Hs.GameBoyButton.A,
            "b", _("B Button"), Hs.GameBoyButton.B,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "select", _("Select"), Hs.GameBoyButton.SELECT,
            "start",  _("Start"),  Hs.GameBoyButton.START,
            null
        );
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->game_boy.buttons, button, pressed);
        });
    }
}

public class Highscore.GameBoy.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = GAME_BOY;

        add_controller_id ("game-boy");
    }

    protected override Highscore.Controller? create_controller (string id) {
        if (id == "game-boy")
            return new Controller (platform, game, id);

        return null;
    }
}
