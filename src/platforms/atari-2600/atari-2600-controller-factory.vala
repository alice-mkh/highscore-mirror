// This file is part of Highscore. License: GPL-3.0-or-later

private abstract class Highscore.Atari2600.BaseController : Highscore.Controller {
    protected void add_switches () {
        add_section ("system");

        var button = new ButtonControl ("tv-type", _("TV Type"));
        button.activate.connect (tv_type_cb);
        add_control ("system", button);

        button = new ButtonControl ("left-difficulty", _("Left Difficulty"));
        button.activate.connect (left_difficulty_cb);
        add_control ("system", button);

        button = new ButtonControl ("right-difficulty", _("Right Difficulty"));
        button.activate.connect (right_difficulty_cb);
        add_control ("system", button);

        button = new ButtonControl ("select", _("Game Select"));
        button.activate.connect (select_cb);
        add_control ("system", button);

        button = new ButtonControl ("reset", _("Game Reset"));
        button.activate.connect (reset_cb);
        add_control ("system", button);
    }

    private void tv_type_cb (bool pressed) {
        if (pressed)
            return;

        var delegate = runner.delegate as RunnerDelegate;

        if (delegate.tv_type == COLOR)
            delegate.tv_type = BLACK_WHITE;
        else
            delegate.tv_type = COLOR;
    }

    private void left_difficulty_cb (bool pressed) {
        if (pressed)
            return;

        var delegate = runner.delegate as RunnerDelegate;

        if (delegate.left_difficulty == ADVANCED)
            delegate.left_difficulty = BEGINNER;
        else
            delegate.left_difficulty = ADVANCED;
    }

    private void right_difficulty_cb (bool pressed) {
        if (pressed)
            return;

        var delegate = runner.delegate as RunnerDelegate;

        if (delegate.right_difficulty == ADVANCED)
            delegate.right_difficulty = BEGINNER;
        else
            delegate.right_difficulty = ADVANCED;
    }

    private void select_cb (bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.select_switch = pressed;
        });
    }

    private void reset_cb (bool pressed) {
        if (pressed)
            runner.reset.begin (false);
    }
}

private class Highscore.Atari2600.JoystickController : BaseController {
    public JoystickController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Joystick Controller");

        add_sections ("joystick", "buttons", null);

        ControlHelpers.add_dpad (
            this, set_pressed,
            "joystick", _("Joystick"),
            Hs.Atari2600JoystickButton.UP,
            Hs.Atari2600JoystickButton.DOWN,
            Hs.Atari2600JoystickButton.LEFT,
            Hs.Atari2600JoystickButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "buttons",
            "button", _("Button"), Hs.Atari2600JoystickButton.FIRE,
            null
        );

        add_switches ();
    }

    protected void set_pressed (int button, bool pressed) {
        if (player > Hs.ATARI_2600_MAX_PLAYERS)
            return;

       runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->atari_2600.joystick[player], button, pressed);
        });
    }
}

private class Highscore.Atari2600.TwoButtonController : JoystickController {
    public TwoButtonController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Sega Genesis Controller");
        icon_name = "platform-mega-drive-symbolic";

        ControlHelpers.add_buttons (
            this, set_pressed, "buttons",
            "two", _("Button 2"), Hs.Atari2600JoystickButton.FIRE_5,
            null
        );
    }
}

private class Highscore.Atari2600.ThreeButtonController : JoystickController {
    public ThreeButtonController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Three-Button Joystick");
        icon_name = "platform-atari-2600-3button-symbolic";

        ControlHelpers.add_buttons (
            this, set_pressed, "buttons",
            "two",   _("Button 2"), Hs.Atari2600JoystickButton.FIRE_5,
            "three", _("Button 3"), Hs.Atari2600JoystickButton.FIRE_9,
            null
        );
    }
}

private class Highscore.Atari2600.PaddleController : BaseController {
    private const double PADDLE_SPEED = 4;

    public PaddleController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Paddle Controller");
        icon_name = "platform-atari-2600-paddle-symbolic";

        add_sections ("knob", "buttons", null);

        var knob = new RotaryControl ("knob", _("Knob"));
        knob.rotated.connect (paddle_rotated_cb);
        add_control ("knob", knob);

        var button = new ButtonControl ("button", _("Button"));
        button.activate.connect (paddle_button_cb);
        add_control ("buttons", button);

        add_switches ();
    }

    private void paddle_rotated_cb (double delta) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.paddle_speed[player] = delta * PADDLE_SPEED;
            state->atari_2600.paddle_axis[player] = double.NAN;
        });
    }

    private void paddle_button_cb (bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.paddle_fire[player] = pressed;
        });
    }
}

private class Highscore.Atari2600.DrivingController : BaseController {
    public DrivingController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Driving Controller");
        icon_name = "platform-atari-2600-paddle-symbolic";

        add_sections ("knob", "buttons", null);

        var driving = new RotaryControl ("knob", _("Knob"));
        driving.rotated.connect (driving_rotated_cb);
        add_control ("knob", driving);

        var button = new ButtonControl ("button", _("Button"));
        button.activate.connect (driving_button_cb);
        add_control ("buttons", button);

        add_switches ();
    }

    private void driving_rotated_cb (double delta) {
        if (player > Hs.ATARI_2600_MAX_PLAYERS)
            return;

        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.driving_axis[player] = delta;
        });
    }

    private void driving_button_cb (bool pressed) {
        if (player > Hs.ATARI_2600_MAX_PLAYERS)
            return;

        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.driving_fire[player] = pressed;
        });
    }
}

public class Highscore.Atari2600.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = ATARI_2600;

        // There are two paddles for each slot, so there are twice as many players
        n_players = Hs.ATARI_2600_MAX_PLAYERS * 2;

        add_controller_id ("atari-2600");
        add_controller_id ("atari-2600-2button");
        add_controller_id ("atari-2600-3button");
        add_controller_id ("atari-2600-paddle");
        add_controller_id ("atari-2600-driving");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "atari-2600")
            return new JoystickController (platform, game, runner, player, id);

        if (id == "atari-2600-2button")
            return new TwoButtonController (platform, game, runner, player, id);

        if (id == "atari-2600-3button")
            return new ThreeButtonController (platform, game, runner, player, id);

        if (id == "atari-2600-paddle")
            return new PaddleController (platform, game, runner, player, id);

        if (id == "atari-2600-driving")
            return new DrivingController (platform, game, runner, player, id);

        return null;
    }
}
