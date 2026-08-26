// This file is part of Highscore. License: GPL-3.0-or-later

private abstract class Highscore.Sg1000.BaseController : Highscore.Controller {
    protected void add_pause () {
        add_section ("system");

        var pause_button = new ButtonControl ("pause", _("Pause Button"));
        pause_button.activate.connect ((runner, player, pressed) => {
            set_pause_button_pressed (runner, pressed);
        });
        pause_button.color = RED;
        add_control ("system", pause_button);
    }

    private void set_pause_button_pressed (Runner runner, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->sg1000.pause_button = pressed;
        });
    }
}

private class Highscore.Sg1000.JoystickController : BaseController {
    public JoystickController (Hs.Platform platform, Game? game, string id) {
        Object (platform: platform, game: game, id: id);
    }

    construct {
        name = _("SG-1000 Joystick");

        add_sections ("joystick", "buttons", null);

        ControlHelpers.add_dpad (
            this, set_pressed,
            "joystick", _("Joystick"),
            Hs.Sg1000Button.UP,
            Hs.Sg1000Button.DOWN,
            Hs.Sg1000Button.LEFT,
            Hs.Sg1000Button.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "buttons",
            "left", _("Left Button"),  Hs.Sg1000Button.ONE,
            "right", _("Right Button"), Hs.Sg1000Button.TWO,
            null
        );

        var joystick = get_control ("joystick") as DpadControl;
        joystick.behavior = THUMBSTICK;

        get_control ("left").color = RED;
        get_control ("right").color = RED;

        add_pause ();
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->sg1000.pad_buttons[player], button, pressed);
        });
    }
}

public class Highscore.Sg1000.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = SG1000;
        n_players = Hs.SG1000_MAX_PLAYERS;

        add_controller_id ("sg-1000");
    }

    protected override Highscore.Controller? create_controller (string id) {
        if (id == "sg-1000")
            return new JoystickController (platform, game, id);

        return null;
    }
}
