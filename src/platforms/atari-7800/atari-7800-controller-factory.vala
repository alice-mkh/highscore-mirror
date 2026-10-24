// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.Atari7800.BaseController : Highscore.Controller {
    private ButtonControl left_difficulty;
    private ButtonControl right_difficulty;
    private ButtonControl pause;
    private ButtonControl select;
    private ButtonControl reset;

    public BaseController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    protected override void add_global_controls () {
        left_difficulty = new ButtonControl ("left-difficulty", _("Left Difficulty"));
        left_difficulty.activate.connect (left_difficulty_cb);

        right_difficulty = new ButtonControl ("right-difficulty", _("Right Difficulty"));
        right_difficulty.activate.connect (right_difficulty_cb);

        pause = new ButtonControl ("pause", _("Pause Button"));
        select = new ButtonControl ("select", _("Select Button"));
        reset = new ButtonControl ("reset", _("Reset Button"));
        reset.activate.connect (reset_cb);

        add_controls (
            "system", left_difficulty, right_difficulty, pause, select, reset, null
        );

        base.add_global_controls ();
    }

    protected override void write_state_global (Hs.InputState* state) {
        state->atari_7800.pause_button = pause.get_pressed ();
        state->atari_7800.select_button = select.get_pressed ();
    }

    private void left_difficulty_cb (bool pressed) {
        if (runner == null || pressed)
            return;

        var delegate = runner.delegate as RunnerDelegate;

        if (delegate.left_difficulty == ADVANCED)
            delegate.left_difficulty = BEGINNER;
        else
            delegate.left_difficulty = ADVANCED;
    }

    private void right_difficulty_cb (bool pressed) {
        if (runner == null || pressed)
            return;

        var delegate = runner.delegate as RunnerDelegate;

        if (delegate.right_difficulty == ADVANCED)
            delegate.right_difficulty = BEGINNER;
        else
            delegate.right_difficulty = ADVANCED;
    }

    private void reset_cb (bool pressed) {
        if (runner != null && pressed)
            runner.reset.begin (false);
    }
}

private class Highscore.Atari7800.JoystickController : BaseController {
    private DpadControl joystick;
    private ButtonControl left;
    private ButtonControl right;

    public JoystickController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Pro-Line Joystick");

        joystick = new DpadControl ("joystick", _("Joystick"));
        add_control ("joystick", joystick);

        left  = new ButtonControl ("left",  _("Left Button"));
        right = new ButtonControl ("right", _("Right Button"));
        add_controls ("buttons", left, right, null);
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.Atari7800JoystickButton.UP,    joystick.get_pressed (UP));
        set_bit (ref buttons, Hs.Atari7800JoystickButton.DOWN,  joystick.get_pressed (DOWN));
        set_bit (ref buttons, Hs.Atari7800JoystickButton.LEFT,  joystick.get_pressed (LEFT));
        set_bit (ref buttons, Hs.Atari7800JoystickButton.RIGHT, joystick.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.Atari7800JoystickButton.ONE,   left.get_pressed ());
        set_bit (ref buttons, Hs.Atari7800JoystickButton.TWO,   right.get_pressed ());

        state->atari_7800.joystick[player] = buttons;
    }
}

private class Highscore.Atari7800.LightGunController : BaseController {
    private PointerControl lightgun;

    public LightGunController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Light Gun");
        icon_name = "platform-atari-7800-lightgun-symbolic";

        lightgun = new PointerControl ("lightgun", _("Light Gun"));
        add_control ("lightgun", lightgun);
        set_for_screen (Highscore.ScreenSet.DEFAULT_SCREEN, lightgun);
    }

    protected override void write_state (Hs.InputState* state) {
        state->atari_7800.lightgun_fire = lightgun.get_pressed ();

        if (state->atari_7800.lightgun_fire) {
            state->atari_7800.lightgun_x = lightgun.get_x ();
            state->atari_7800.lightgun_y = lightgun.get_y ();
        }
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

    protected override Highscore.Controller create_global_controller (Runner? runner) {
        return new BaseController (
            platform, game, runner, Highscore.Controller.GLOBAL_PLAYER, "global"
        );
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "atari-7800")
            return new JoystickController (platform, game, runner, player, id);

        if (id == "atari-7800-lightgun")
            return new LightGunController (platform, game, runner, player, id);

        return null;
    }
}
