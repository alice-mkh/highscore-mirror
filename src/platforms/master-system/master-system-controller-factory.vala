// This file is part of Highscore. License: GPL-3.0-or-later

private abstract class Highscore.MasterSystem.BaseController : Highscore.Controller {
    protected void add_pause () {
        add_section ("system");

        var pause_button = new ButtonControl ("pause", _("Pause Button"));
        pause_button.activate.connect (set_pause_button_pressed);
        add_control ("system", pause_button);

        if (RegionUtils.get_current () == ASIA)
            pause_button.color = YELLOW;
    }

    private void set_pause_button_pressed (bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->master_system.pause_button = pressed;
        });
    }
}

private class Highscore.MasterSystem.PadController : BaseController {
    public PadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Control Pad");

        add_sections ("dpad", "face-buttons", null);

        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Directional Button"),
            Hs.MasterSystemButton.UP,
            Hs.MasterSystemButton.DOWN,
            Hs.MasterSystemButton.LEFT,
            Hs.MasterSystemButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "one", _("Button 1"), Hs.MasterSystemButton.ONE,
            "two", _("Button 2"), Hs.MasterSystemButton.TWO,
            null
        );

        var dpad = get_control ("dpad") as DpadControl;
        dpad.behavior = LOOSE;

        add_pause ();

        if (RegionUtils.get_current () == ASIA)
            diagram_name = "sega-mark-iii";
    }

    private void set_pressed (int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->master_system.pad_buttons[player], button, pressed);
        });
    }
}

private class Highscore.MasterSystem.LightPhaserController : BaseController {
    public LightPhaserController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Light Phaser");
        icon_name = "platform-master-system-light-phaser-symbolic";

        add_section ("phaser");

        var phaser = new PointerControl ("phaser", _("Light Phaser"));
        phaser.pressed.connect (phaser_fire_cb);
        phaser.moved.connect (phaser_fire_cb);
        phaser.released.connect (phaser_stop_cb);
        add_control ("phaser", phaser);

        set_for_screen (Highscore.ScreenSet.DEFAULT_SCREEN, phaser);

        add_pause ();
    }

    private void phaser_fire_cb (double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            state->master_system.light_phaser_fire = true;
            state->master_system.light_phaser_x = x;
            state->master_system.light_phaser_y = y;
        });
    }

    private void phaser_stop_cb () {
        runner.input_buffer.modify_input_state (state => {
            state->master_system.light_phaser_fire = false;
        });
    }
}

private class Highscore.MasterSystem.PaddleController : BaseController {
    private const double PADDLE_SPEED = 4;

    public PaddleController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Paddle Control");
        icon_name = "platform-master-system-paddle-symbolic";

        add_sections ("paddle", "buttons", null);

        var paddle = new RotaryControl ("paddle", _("Paddle"));
        paddle.rotated.connect (paddle_rotated_cb);
        add_control ("paddle", paddle);

        var button = new ButtonControl ("button", _("Fire Button"));
        button.activate.connect (paddle_button_cb);
        add_control ("buttons", button);

        add_pause ();
    }

    private void paddle_rotated_cb (double delta) {
        runner.input_buffer.modify_input_state (state => {
            state->master_system.paddle_speed = delta * PADDLE_SPEED;
            state->master_system.paddle_position = double.NAN;
        });
    }

    private void paddle_button_cb (bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->master_system.paddle_button = pressed;
        });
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
