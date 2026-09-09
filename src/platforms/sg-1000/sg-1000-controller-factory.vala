// This file is part of Highscore. License: GPL-3.0-or-later

private abstract class Highscore.Sg1000.BaseController : Highscore.Controller {
    private ButtonControl pause;

    protected void add_pause () {
        pause = new ButtonControl ("pause", _("Pause Button"));
        pause.enabled = (player == 0);
        pause.color = RED;
        add_control ("system", pause);

        top_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("system"),
            }),
        });
    }

    protected override void write_state (Hs.InputState* state) {
        if (player == 0)
            state->sg1000.pause_button = pause.get_pressed ();
    }
}

private class Highscore.Sg1000.JoystickController : BaseController {
    private DpadControl joystick;
    private ButtonControl left;
    private ButtonControl right;

    public JoystickController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("SG-1000 Joystick");

        joystick = new DpadControl ("joystick", _("Joystick"));
        joystick.behavior = THUMBSTICK;
        add_control ("joystick", joystick);

        left  = new ButtonControl ("left",  _("Left Button"));
        right = new ButtonControl ("right", _("Right Button"));
        left.color = right.color = RED;
        add_controls ("buttons", left, right, null);

        add_pause ();

        left_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("buttons", { "left" }),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("joystick"),
                new ControllerLayout.Spacing (),
            }),
        });

        right_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("buttons", { "right" }),
                new ControllerLayout.Spacing (),
            }),
        });
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.Sg1000Button.UP,    joystick.get_pressed (UP));
        set_bit (ref buttons, Hs.Sg1000Button.DOWN,  joystick.get_pressed (DOWN));
        set_bit (ref buttons, Hs.Sg1000Button.LEFT,  joystick.get_pressed (LEFT));
        set_bit (ref buttons, Hs.Sg1000Button.RIGHT, joystick.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.Sg1000Button.ONE,   left.get_pressed ());
        set_bit (ref buttons, Hs.Sg1000Button.TWO,   right.get_pressed ());

        state->sg1000.pad_buttons[player] = buttons;

        base.write_state (state);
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

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "sg-1000")
            return new JoystickController (platform, game, runner, player, id);

        return null;
    }
}
