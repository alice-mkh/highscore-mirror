// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.NeoGeoPocket.Controller : Highscore.Controller {
    public Controller (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Neo Geo Pocket");

        add_sections ("joystick", "face-buttons", "menu", null);

        ControlHelpers.add_dpad (
            this, set_pressed,
            "joystick", _("Joystick"),
            Hs.NeoGeoPocketButton.UP,
            Hs.NeoGeoPocketButton.DOWN,
            Hs.NeoGeoPocketButton.LEFT,
            Hs.NeoGeoPocketButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "a", _("A Button"), Hs.NeoGeoPocketButton.A,
            "b", _("B Button"), Hs.NeoGeoPocketButton.B,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "option", _("Option Button"), Hs.NeoGeoPocketButton.OPTION,
            null
        );

        var joystick = get_control ("joystick") as DpadControl;
        joystick.behavior = THUMBSTICK;
    }

    private void set_pressed (int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->neo_geo_pocket.buttons, button, pressed);
        });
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
