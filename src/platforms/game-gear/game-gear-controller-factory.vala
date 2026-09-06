// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.GameGear.Controller : Highscore.Controller {
    private DpadControl dpad;
    private ButtonControl one;
    private ButtonControl two;
    private ButtonControl start;

    public Controller (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Game Gear");

        dpad = new DpadControl ("dpad", _("Directional Button"));
        add_control ("dpad", dpad);

        one = new ButtonControl ("one", _("Button 1"));
        two = new ButtonControl ("two", _("Button 2"));
        add_controls ("face-buttons", one, two, null);

        start  = new ButtonControl ("start", _("Start Button"));
        add_control ("menu", start);
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.GameGearButton.UP,    dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.GameGearButton.DOWN,  dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.GameGearButton.LEFT,  dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.GameGearButton.RIGHT, dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.GameGearButton.ONE,   one.get_pressed ());
        set_bit (ref buttons, Hs.GameGearButton.TWO,   two.get_pressed ());
        set_bit (ref buttons, Hs.GameGearButton.START, start.get_pressed ());

        state->game_gear.buttons = buttons;
    }
}

internal class Highscore.GameGear.ControllerFactory : Highscore.ControllerFactory {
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
