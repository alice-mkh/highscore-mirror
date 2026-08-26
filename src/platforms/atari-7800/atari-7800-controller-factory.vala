// This file is part of Highscore. License: GPL-3.0-or-later

private abstract class Highscore.Atari7800.BaseController : Highscore.Controller {
    protected void add_system () {
        add_section ("system");

        var button = new ButtonControl ("left-difficulty", _("Left Difficulty"));
        button.activate.connect (left_difficulty_cb);
        add_control ("system", button);

        button = new ButtonControl ("right-difficulty", _("Right Difficulty"));
        button.activate.connect (right_difficulty_cb);
        add_control ("system", button);

        button = new ButtonControl ("pause", _("Pause Button"));
        button.activate.connect (pause_cb);
        add_control ("system", button);

        button = new ButtonControl ("select", _("Select Button"));
        button.activate.connect (select_cb);
        add_control ("system", button);

        button = new ButtonControl ("reset", _("Reset Button"));
        button.activate.connect (reset_cb);
        add_control ("system", button);
    }

    private static void left_difficulty_cb (Runner runner, uint player, bool pressed) {
        if (pressed)
            return;

        var delegate = runner.delegate as RunnerDelegate;

        if (delegate.left_difficulty == ADVANCED)
            delegate.left_difficulty = BEGINNER;
        else
            delegate.left_difficulty = ADVANCED;
    }

    private static void right_difficulty_cb (Runner runner, uint player, bool pressed) {
        if (pressed)
            return;

        var delegate = runner.delegate as RunnerDelegate;

        if (delegate.right_difficulty == ADVANCED)
            delegate.right_difficulty = BEGINNER;
        else
            delegate.right_difficulty = ADVANCED;
    }

    private static void pause_cb (Runner runner, uint player, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_7800.pause_button = pressed;
        });
    }

    private static void select_cb (Runner runner, uint player, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_7800.select_button = pressed;
        });
    }

    private static void reset_cb (Runner runner, uint player, bool pressed) {
        if (pressed)
            runner.reset.begin (false);
    }
}

private class Highscore.Atari7800.JoystickController : BaseController {
    public JoystickController (Hs.Platform platform, Game? game, string id) {
        Object (platform: platform, game: game, id: id);
    }

    construct {
        name = _("Pro-Line Joystick");

        add_sections ("joystick", "buttons", null);

        ControlHelpers.add_dpad (
            this, set_pressed,
            "joystick", _("Joystick"),
            Hs.Atari7800JoystickButton.UP,
            Hs.Atari7800JoystickButton.DOWN,
            Hs.Atari7800JoystickButton.LEFT,
            Hs.Atari7800JoystickButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "buttons",
            "left",  _("Left Button"),  Hs.Atari7800JoystickButton.ONE,
            "right", _("Right Button"), Hs.Atari7800JoystickButton.TWO,
            null
        );

        add_system ();
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->atari_7800.joystick[player], button, pressed);
        });
    }
}

private class Highscore.Atari7800.LightGunController : BaseController {
    public LightGunController (Hs.Platform platform, Game? game, string id) {
        Object (platform: platform, game: game, id: id);
    }

    construct {
        name = _("Light Gun");
        icon_name = "platform-atari-7800-lightgun-symbolic";

        add_section ("lightgun");

        var lightgun = new PointerControl ("lightgun", _("Light Gun"));
        lightgun.pressed.connect (lightgun_fire_cb);
        lightgun.moved.connect (lightgun_fire_cb);
        lightgun.released.connect (lightgun_stop_cb);
        add_control ("lightgun", lightgun);

        set_for_screen (Highscore.ScreenSet.DEFAULT_SCREEN, lightgun);

        add_system ();
    }

    private static void lightgun_fire_cb (Runner runner, uint player, double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_7800.lightgun_fire = true;
            state->atari_7800.lightgun_x = x;
            state->atari_7800.lightgun_y = y;
        });
    }

    private static void lightgun_stop_cb (Runner runner, uint player) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_7800.lightgun_fire = false;
        });
    }
}

public class Highscore.Atari7800.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = ATARI_7800;
        n_players = Hs.ATARI_7800_MAX_PLAYERS;

        add_controller_id ("atari-7800");
        add_controller_id ("atari-7800-lightgun");
    }

    protected override Highscore.Controller? create_controller (string id) {
        if (id == "atari-7800")
            return new JoystickController (platform, game, id);

        if (id == "atari-7800-lightgun")
            return new LightGunController (platform, game, id);

        return null;
    }
}
