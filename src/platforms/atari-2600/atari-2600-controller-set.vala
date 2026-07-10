// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Atari2600.ControllerSet : PlatformControllerSet {
    private const double PADDLE_SPEED = 4;

    public ControllerSet (Game? game) {
        Object (game: game);
    }

    construct {
        platform = ATARI_2600;

        // There are two paddles for each slot, so there are twice as many players
        n_players = Hs.ATARI_2600_MAX_PLAYERS * 2;

        var controller = new PlatformController (
            platform, game, "atari-2600", _("Joystick Controller")
        );
        controller.add_sections ("joystick", "buttons", null);

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "joystick", _("Joystick"),
            Hs.Atari2600JoystickButton.UP,
            Hs.Atari2600JoystickButton.DOWN,
            Hs.Atari2600JoystickButton.LEFT,
            Hs.Atari2600JoystickButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "buttons",
            "button", _("Button"), Hs.Atari2600JoystickButton.FIRE,
            null
        );

        add_switches (controller);
        add_controller (controller);
        default_controller = "atari-2600";

        // genesis controller (2 buttons)

        controller = new PlatformController (
            platform, game,
            "atari-2600-2button",
            _("Sega Genesis Controller"),
            "platform-mega-drive-symbolic"
        );
        controller.add_sections ("joystick", "buttons", null);

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "joystick", _("Joystick"),
            Hs.Atari2600JoystickButton.UP,
            Hs.Atari2600JoystickButton.DOWN,
            Hs.Atari2600JoystickButton.LEFT,
            Hs.Atari2600JoystickButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "buttons",
            "one", _("Button 1"), Hs.Atari2600JoystickButton.FIRE,
            "two", _("Button 2"), Hs.Atari2600JoystickButton.FIRE_5,
            null
        );

        add_switches (controller);
        add_controller (controller);

        // 3-button joysticks (joy2bplus and boostergrip)

        controller = new PlatformController (
            platform, game,
            "atari-2600-3button",
            _("Three-Button Joystick"),
            "platform-atari-2600-3button-symbolic"
        );
        controller.add_sections ("joystick", "buttons", null);

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "joystick", _("Joystick"),
            Hs.Atari2600JoystickButton.UP,
            Hs.Atari2600JoystickButton.DOWN,
            Hs.Atari2600JoystickButton.LEFT,
            Hs.Atari2600JoystickButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "buttons",
            "one",   _("Button 1"), Hs.Atari2600JoystickButton.FIRE,
            "two",   _("Button 2"), Hs.Atari2600JoystickButton.FIRE_5,
            "three", _("Button 3"), Hs.Atari2600JoystickButton.FIRE_9,
            null
        );

        add_switches (controller);
        add_controller (controller);

        // paddle

        controller = new PlatformController (
            platform, game,
            "atari-2600-paddle",
            _("Paddle Controller"),
            "platform-atari-2600-paddle-symbolic"
        );
        controller.add_sections ("knob", "buttons", null);

        var knob = new RotaryControl ("knob", _("Knob"));
        knob.rotated.connect (paddle_rotated_cb);
        controller.add_control ("knob", knob);

        var button = new ButtonControl ("button", _("Button"));
        button.activate.connect (paddle_button_cb);
        controller.add_control ("buttons", button);

        add_switches (controller);
        add_controller (controller);

        // driving

        controller = new PlatformController (
            platform, game,
            "atari-2600-driving",
            _("Driving Controller"),
            "platform-atari-2600-paddle-symbolic"
        );
        controller.add_sections ("knob", "buttons", null);

        var driving = new RotaryControl ("knob", _("Knob"));
        driving.rotated.connect (driving_rotated_cb);
        controller.add_control ("knob", driving);

        button = new ButtonControl ("button", _("Button"));
        button.activate.connect (driving_button_cb);
        controller.add_control ("buttons", button);

        add_switches (controller);
        add_controller (controller);
    }

    private void add_switches (PlatformController controller) {
        controller.add_section ("system");

        var button = new ButtonControl ("tv-type", _("TV Type"));
        button.activate.connect (tv_type_cb);
        controller.add_control ("system", button);

        button = new ButtonControl ("left-difficulty", _("Left Difficulty"));
        button.activate.connect (left_difficulty_cb);
        controller.add_control ("system", button);

        button = new ButtonControl ("right-difficulty", _("Right Difficulty"));
        button.activate.connect (right_difficulty_cb);
        controller.add_control ("system", button);

        button = new ButtonControl ("select", _("Game Select"));
        button.activate.connect (select_cb);
        controller.add_control ("system", button);

        button = new ButtonControl ("reset", _("Game Reset"));
        button.activate.connect (reset_cb);
        controller.add_control ("system", button);
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        if (player > Hs.ATARI_2600_MAX_PLAYERS)
            return;

       runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->atari_2600.joystick[player], button, pressed);
        });
    }

    private static void tv_type_cb (Runner runner, uint player, bool pressed) {
        if (pressed)
            return;

        var delegate = runner.delegate as RunnerDelegate;

        if (delegate.tv_type == COLOR)
            delegate.tv_type = BLACK_WHITE;
        else
            delegate.tv_type = COLOR;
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

    private static void select_cb (Runner runner, uint player, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.select_switch = pressed;
        });
    }

    private static void reset_cb (Runner runner, uint player, bool pressed) {
        if (pressed)
            runner.reset.begin (false);
    }

    private void paddle_rotated_cb (Runner runner, uint player, double delta) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.paddle_speed[player] = delta * PADDLE_SPEED;
            state->atari_2600.paddle_axis[player] = double.NAN;
        });
    }

    private void paddle_button_cb (Runner runner, uint player, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.paddle_fire[player] = pressed;
        });
    }

    private void driving_rotated_cb (Runner runner, uint player, double delta) {
        if (player > Hs.ATARI_2600_MAX_PLAYERS)
            return;

        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.driving_axis[player] = delta;
        });
    }

    private void driving_button_cb (Runner runner, uint player, bool pressed) {
        if (player > Hs.ATARI_2600_MAX_PLAYERS)
            return;

        runner.input_buffer.modify_input_state (state => {
            state->atari_2600.driving_fire[player] = pressed;
        });
    }
}
