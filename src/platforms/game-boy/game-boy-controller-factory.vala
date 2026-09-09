// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.GameBoy.Controller : Highscore.Controller {
    private DpadControl dpad;
    private ButtonControl a;
    private ButtonControl b;
    private ButtonControl select;
    private ButtonControl start;

    public Controller (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Game Boy");

        dpad = new DpadControl ("dpad", _("Control Pad"));
        add_control ("dpad", dpad);

        a = new ButtonControl ("a", _("A Button"));
        b = new ButtonControl ("b", _("B Button"));
        add_controls ("face-buttons", a, b, null);

        select = new ButtonControl ("select", _("Select"));
        start  = new ButtonControl ("start",  _("Start"));
        add_controls ("menu", select, start, null);

        bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("menu"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
            }),
        });
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.GameBoyButton.UP,     dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.GameBoyButton.DOWN,   dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.GameBoyButton.LEFT,   dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.GameBoyButton.RIGHT,  dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.GameBoyButton.A,      a.get_pressed ());
        set_bit (ref buttons, Hs.GameBoyButton.B,      b.get_pressed ());
        set_bit (ref buttons, Hs.GameBoyButton.SELECT, select.get_pressed ());
        set_bit (ref buttons, Hs.GameBoyButton.START,  start.get_pressed ());

        state->game_boy.buttons = buttons;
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

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "game-boy")
            return new Controller (platform, game, runner, player, id);

        return null;
    }
}
