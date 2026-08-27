// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.GameGear.Controller : Highscore.Controller {
    public Controller (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Game Gear");

        add_sections ("dpad", "face-buttons", "menu", null);

        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Directional Button"),
            Hs.GameGearButton.UP,
            Hs.GameGearButton.DOWN,
            Hs.GameGearButton.LEFT,
            Hs.GameGearButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "one", _("Button 1"), Hs.GameGearButton.ONE,
            "two", _("Button 2"), Hs.GameGearButton.TWO,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "start", _("Start Button"), Hs.GameGearButton.START,
            null
        );
    }

    private void set_pressed (int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->game_gear.buttons, button, pressed);
        });
    }
}

public class Highscore.GameGear.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = GAME_GEAR;

        add_controller_id ("game-gear");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "game-gear")
            return new Controller (platform, game, runner, player, id);

        return null;
    }
}
