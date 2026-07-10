// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MasterSystem.ControllerSet : PlatformControllerSet {
    private const double PADDLE_SPEED = 4;

    public ControllerSet (Game? game) {
        Object (game: game);
    }

    construct {
        platform = MASTER_SYSTEM;
        n_players = Hs.MASTER_SYSTEM_MAX_PLAYERS;

        var controller = new PlatformController (
            platform, game, "master-system", _("Control Pad")
        );
        controller.add_sections ("dpad", "face-buttons", null);

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "dpad", _("Directional Button"),
            Hs.MasterSystemButton.UP,
            Hs.MasterSystemButton.DOWN,
            Hs.MasterSystemButton.LEFT,
            Hs.MasterSystemButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "face-buttons",
            "one", _("Button 1"), Hs.MasterSystemButton.ONE,
            "two", _("Button 2"), Hs.MasterSystemButton.TWO,
            null
        );

        var dpad = controller.get_control ("dpad") as DpadControl;
        dpad.behavior = LOOSE;

        add_pause (controller);

        if (RegionUtils.get_current () == ASIA)
            controller.diagram_name = "sega-mark-iii";

        add_controller (controller);

        // light phaser

        controller = new PlatformController (
            platform, game,
            "master-system-light-phaser",
            _("Light Phaser"),
            "platform-master-system-light-phaser-symbolic"
        );
        controller.add_section ("phaser");

        var phaser = new PointerControl ("phaser", _("Light Phaser"));
        phaser.pressed.connect (phaser_fire_cb);
        phaser.moved.connect (phaser_fire_cb);
        phaser.released.connect (phaser_stop_cb);
        controller.add_control ("phaser", phaser);

        controller.set_for_screen (Highscore.ScreenSet.DEFAULT_SCREEN, phaser);

        add_pause (controller);
        add_controller (controller);

        // paddle

        controller = new PlatformController (
            platform, game,
            "master-system-paddle",
            _("Paddle Control"),
            "platform-master-system-paddle-symbolic"
        );
        controller.add_sections ("paddle", "buttons", null);

        var paddle = new RotaryControl ("paddle", _("Paddle"));
        paddle.rotated.connect (paddle_rotated_cb);
        controller.add_control ("paddle", paddle);

        var button = new ButtonControl ("button", _("Fire Button"));
        button.activate.connect (paddle_button_cb);
        controller.add_control ("buttons", button);

        add_pause (controller);
        add_controller (controller);

        default_controller = "master-system";
    }

    private void add_pause (PlatformController controller) {
        controller.add_section ("system");

        var pause_button = new ButtonControl ("pause", _("Pause Button"));
        pause_button.activate.connect ((runner, player, pressed) => {
            set_pause_button_pressed (runner, pressed);
        });
        controller.add_control ("system", pause_button);

        if (RegionUtils.get_current () == ASIA)
            pause_button.color = YELLOW;
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->master_system.pad_buttons[player], button, pressed);
        });
    }

    private static void phaser_fire_cb (Runner runner, uint player, double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            state->master_system.light_phaser_fire = true;
            state->master_system.light_phaser_x = x;
            state->master_system.light_phaser_y = y;
        });
    }

    private static void phaser_stop_cb (Runner runner, uint player) {
        runner.input_buffer.modify_input_state (state => {
            state->master_system.light_phaser_fire = false;
        });
    }

    private static void paddle_rotated_cb (Runner runner, uint player, double delta) {
        runner.input_buffer.modify_input_state (state => {
            state->master_system.paddle_speed = delta * PADDLE_SPEED;
            state->master_system.paddle_position = double.NAN;
        });
    }

    private static void paddle_button_cb (Runner runner, uint player, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->master_system.paddle_button = pressed;
        });
    }

    private void set_pause_button_pressed (Runner runner, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->master_system.pause_button = pressed;
        });
    }
}
