// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.Atari2600.BaseController : Highscore.Controller {
    private ButtonControl tv_type;
    private ButtonControl left_difficulty;
    private ButtonControl right_difficulty;
    private ButtonControl select;
    private ButtonControl reset;

    public BaseController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    protected override void add_global_controls () {
        tv_type = new ButtonControl ("tv-type", _("TV Type"));
        tv_type.activate.connect (tv_type_cb);

        left_difficulty = new ButtonControl ("left-difficulty", _("Left Difficulty"));
        left_difficulty.activate.connect (left_difficulty_cb);

        right_difficulty = new ButtonControl ("right-difficulty", _("Right Difficulty"));
        right_difficulty.activate.connect (right_difficulty_cb);

        select = new ButtonControl ("select", _("Game Select"));

        reset = new ButtonControl ("reset", _("Game Reset"));
        reset.activate.connect (reset_cb);

        add_controls ("system", tv_type, left_difficulty, right_difficulty, select, reset, null);

        base.add_global_controls ();
    }

    protected override void write_state_global (Hs.InputState* state) {
        state->atari_2600.select_switch = select.get_pressed ();
    }

    private void tv_type_cb (bool pressed) {
        if (pressed || runner == null)
            return;

        var delegate = runner.delegate as RunnerDelegate;

        if (delegate.tv_type == COLOR)
            delegate.tv_type = BLACK_WHITE;
        else
            delegate.tv_type = COLOR;
    }

    private void left_difficulty_cb (bool pressed) {
        if (pressed || runner == null)
            return;

        var delegate = runner.delegate as RunnerDelegate;

        if (delegate.left_difficulty == ADVANCED)
            delegate.left_difficulty = BEGINNER;
        else
            delegate.left_difficulty = ADVANCED;
    }

    private void right_difficulty_cb (bool pressed) {
        if (pressed || runner == null)
            return;

        var delegate = runner.delegate as RunnerDelegate;

        if (delegate.right_difficulty == ADVANCED)
            delegate.right_difficulty = BEGINNER;
        else
            delegate.right_difficulty = ADVANCED;
    }

    private void reset_cb (bool pressed) {
        if (pressed || runner == null)
            runner.reset.begin (false);
    }
}

private class Highscore.Atari2600.JoystickController : BaseController {
    private DpadControl joystick;
    private ButtonControl button;

    public JoystickController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Joystick Controller");

        joystick = new DpadControl ("joystick", _("Joystick"));
        joystick.behavior = THUMBSTICK;
        add_control ("joystick", joystick);

        button = new ButtonControl ("button", _("Button"));
        button.color = RED;
        add_control ("buttons", button);
    }

    protected override void write_state (Hs.InputState* state) {
        if (player >= Hs.ATARI_2600_MAX_PLAYERS * 2)
            return;

        uint32 buttons = 0;

        set_bit (ref buttons, Hs.Atari2600JoystickButton.UP,    joystick.get_pressed (UP));
        set_bit (ref buttons, Hs.Atari2600JoystickButton.DOWN,  joystick.get_pressed (DOWN));
        set_bit (ref buttons, Hs.Atari2600JoystickButton.LEFT,  joystick.get_pressed (LEFT));
        set_bit (ref buttons, Hs.Atari2600JoystickButton.RIGHT, joystick.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.Atari2600JoystickButton.FIRE,  button.get_pressed ());

        state->atari_2600.joystick[player] = buttons;
    }
}

private class Highscore.Atari2600.TwoButtonController : JoystickController {
    private ButtonControl button_2;

    public TwoButtonController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Sega Genesis Controller");
        icon_name = "platform-mega-drive-symbolic";

        button_2 = new ButtonControl ("two", _("Button 2"));
        add_control ("buttons", button_2);
    }

    protected override void write_state (Hs.InputState* state) {
        if (player >= Hs.ATARI_2600_MAX_PLAYERS * 2)
            return;

        base.write_state (state);

        uint32 buttons = state->atari_2600.joystick[player];

        set_bit (ref buttons, Hs.Atari2600JoystickButton.FIRE_5, button_2.get_pressed ());

        state->atari_2600.joystick[player] = buttons;
    }
}

private class Highscore.Atari2600.ThreeButtonController : TwoButtonController {
    private ButtonControl button_3;

    public ThreeButtonController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Three-Button Joystick");
        icon_name = "platform-atari-2600-3button-symbolic";

        button_3 = new ButtonControl ("three", _("Button 3"));
        add_control ("buttons", button_3);
    }

    protected override void write_state (Hs.InputState* state) {
        if (player >= Hs.ATARI_2600_MAX_PLAYERS * 2)
            return;

        base.write_state (state);

        uint32 buttons = state->atari_2600.joystick[player];

        set_bit (ref buttons, Hs.Atari2600JoystickButton.FIRE_9, button_3.get_pressed ());

        state->atari_2600.joystick[player] = buttons;
    }
}

private class Highscore.Atari2600.PaddleController : BaseController {
    private const double PADDLE_SPEED = 4;

    private RotaryControl knob;
    private ButtonControl button;

    public PaddleController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Paddle Controller");
        icon_name = "platform-atari-2600-paddle-symbolic";

        knob = new RotaryControl ("knob", _("Knob"));
        add_control ("knob", knob);

        button = new ButtonControl ("button", _("Button"));
        add_control ("buttons", button);
    }

    protected override void write_state (Hs.InputState* state) {
        state->atari_2600.paddle_speed[player] = knob.get_delta () * PADDLE_SPEED;
        state->atari_2600.paddle_axis[player] = double.NAN;
        state->atari_2600.paddle_fire[player] = button.get_pressed ();
    }
}

private class Highscore.Atari2600.DrivingController : BaseController {
    private RotaryControl knob;
    private ButtonControl button;

    public DrivingController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Driving Controller");
        icon_name = "platform-atari-2600-paddle-symbolic";

        knob = new RotaryControl ("knob", _("Knob"));
        add_control ("knob", knob);

        button = new ButtonControl ("button", _("Button"));
        add_control ("buttons", button);
    }

    protected override void write_state (Hs.InputState* state) {
        if (player >= Hs.ATARI_2600_MAX_PLAYERS * 2)
            return;

        state->atari_2600.driving_axis[player] = knob.get_delta ();
        state->atari_2600.driving_fire[player] = button.get_pressed ();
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

    protected override Highscore.Controller create_global_controller (Runner? runner) {
        return new BaseController (
            platform, game, runner, Highscore.Controller.GLOBAL_PLAYER, "global"
        );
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
