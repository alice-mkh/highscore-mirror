// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.NeoGeoPocket.Controller : Highscore.Controller {
    private DpadControl joystick;
    private ButtonControl a;
    private ButtonControl b;
    private ButtonControl option;

    public Controller (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Neo Geo Pocket");

        joystick = new DpadControl ("joystick", _("Joystick"));
        joystick.behavior = THUMBSTICK;
        add_control ("joystick", joystick);

        a = new ButtonControl ("a", _("A Button"));
        b = new ButtonControl ("b", _("B Button"));
        add_controls ("face-buttons", a, b, null);

        option = new ButtonControl ("option", _("Option Button"));
        add_control ("menu", option);

        top_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("menu"),
            }),
        });

        bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("joystick"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
            }),
        });
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.NeoGeoPocketButton.UP,     joystick.get_pressed (UP));
        set_bit (ref buttons, Hs.NeoGeoPocketButton.DOWN,   joystick.get_pressed (DOWN));
        set_bit (ref buttons, Hs.NeoGeoPocketButton.LEFT,   joystick.get_pressed (LEFT));
        set_bit (ref buttons, Hs.NeoGeoPocketButton.RIGHT,  joystick.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.NeoGeoPocketButton.A,      a.get_pressed ());
        set_bit (ref buttons, Hs.NeoGeoPocketButton.B,      b.get_pressed ());
        set_bit (ref buttons, Hs.NeoGeoPocketButton.OPTION, option.get_pressed ());

        state->game_boy.buttons = buttons;
    }
}

public class Highscore.NeoGeoPocket.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = NEO_GEO_POCKET;

        add_controller_id ("neo-geo-pocket");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "neo-geo-pocket")
            return new Controller (platform, game, runner, player, id);

        return null;
    }
}
