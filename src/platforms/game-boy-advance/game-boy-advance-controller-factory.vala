// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.GameBoyAdvance.Controller : Highscore.Controller {
    public Controller (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Game Boy Advance");

        add_sections (
            "dpad", "face-buttons", "shoulder-buttons", "menu", null
        );

        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Control Pad"),
            Hs.GameBoyAdvanceButton.UP,
            Hs.GameBoyAdvanceButton.DOWN,
            Hs.GameBoyAdvanceButton.LEFT,
            Hs.GameBoyAdvanceButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "a", _("A Button"), Hs.GameBoyAdvanceButton.A,
            "b", _("B Button"), Hs.GameBoyAdvanceButton.B,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "shoulder-buttons",
            "l", _("L Button"), Hs.GameBoyAdvanceButton.L,
            "r", _("R Button"), Hs.GameBoyAdvanceButton.R,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "select", _("Select"), Hs.GameBoyAdvanceButton.SELECT,
            "start",  _("Start"),  Hs.GameBoyAdvanceButton.START,
            null
        );
    }

    private void set_pressed (int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->game_boy_advance.buttons, button, pressed);
        });
    }
}

public class Highscore.GameBoyAdvance.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = GAME_BOY_ADVANCE;

        add_controller_id ("game-boy-advance");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "game-boy-advance")
            return new Controller (platform, game, runner, player, id);

        return null;
    }
}
