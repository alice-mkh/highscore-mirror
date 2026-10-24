// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.MasterSystem.BaseController : Highscore.Controller {
    private ButtonControl pause;

    public BaseController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    protected override void add_global_controls () {
        pause = new ButtonControl ("pause", _("Pause Button"));
        add_control ("system", pause);

        if (RegionUtils.get_current () == ASIA)
            pause.color = YELLOW;

        base.add_global_controls ();
    }

    protected override void write_state_global (Hs.InputState* state) {
        state->master_system.pause_button = pause.get_pressed ();
    }
}

private class Highscore.MasterSystem.PadController : BaseController {
    private DpadControl dpad;
    private ButtonControl one;
    private ButtonControl two;

    public PadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Control Pad");

        dpad = new DpadControl ("dpad", _("Directional Button"));
        dpad.behavior = LOOSE;
        add_control ("dpad", dpad);

        one = new ButtonControl ("one", _("Button 1"));
        two = new ButtonControl ("two", _("Button 2"));
        add_controls ("face-buttons", one, two, null);

        if (RegionUtils.get_current () == ASIA)
            diagram_name = "sega-mark-iii";
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.MasterSystemButton.UP,    dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.MasterSystemButton.DOWN,  dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.MasterSystemButton.LEFT,  dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.MasterSystemButton.RIGHT, dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.MasterSystemButton.ONE,   one.get_pressed ());
        set_bit (ref buttons, Hs.MasterSystemButton.TWO,   two.get_pressed ());

        state->master_system.pad_buttons[player] = buttons;
    }
}

private class Highscore.MasterSystem.LightPhaserController : BaseController {
    private PointerControl phaser;

    public LightPhaserController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Light Phaser");
        icon_name = "platform-master-system-light-phaser-symbolic";

        phaser = new PointerControl ("phaser", _("Light Phaser"));
        add_control ("phaser", phaser);
        set_for_screen (Highscore.ScreenSet.DEFAULT_SCREEN, phaser);
    }

    protected override void write_state (Hs.InputState* state) {
        state->master_system.light_phaser_fire = phaser.get_pressed ();

        if (state->master_system.light_phaser_fire) {
            state->master_system.light_phaser_x = phaser.get_x ();
            state->master_system.light_phaser_y = phaser.get_y ();
        }
    }
}

private class Highscore.MasterSystem.PaddleController : BaseController {
    private const double PADDLE_SPEED = 4;

    private RotaryControl paddle;
    private ButtonControl button;

    public PaddleController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Paddle Control");
        icon_name = "platform-master-system-paddle-symbolic";

        paddle = new RotaryControl ("paddle", _("Paddle"));
        add_control ("paddle", paddle);

        button = new ButtonControl ("button", _("Fire Button"));
        add_control ("button", button);
    }

    protected override void write_state (Hs.InputState* state) {
        state->master_system.paddle_speed = paddle.get_delta () * PADDLE_SPEED;
        state->master_system.paddle_position = double.NAN;
        state->master_system.paddle_button = button.get_pressed ();
    }
}

public class Highscore.MasterSystem.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = MASTER_SYSTEM;
        n_players = Hs.MASTER_SYSTEM_MAX_PLAYERS;

        add_controller_id ("master-system");
        add_controller_id ("master-system-light-phaser");
        add_controller_id ("master-system-paddle");
    }

    protected override Highscore.Controller create_global_controller (Runner? runner) {
        return new BaseController (
            platform, game, runner, Highscore.Controller.GLOBAL_PLAYER, "global"
        );
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "master-system")
            return new PadController (platform, game, runner, player, id);

        if (id == "master-system-light-phaser")
            return new LightPhaserController (platform, game, runner, player, id);

        if (id == "master-system-paddle")
            return new PaddleController (platform, game, runner, player, id);

        return null;
    }
}
