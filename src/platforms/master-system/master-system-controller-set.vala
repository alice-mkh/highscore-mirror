// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MasterSystem.ControllerSet : PlatformControllerSet {
    construct {
        platform = MASTER_SYSTEM;
        n_players = Hs.MASTER_SYSTEM_MAX_PLAYERS;

        var controller = new PlatformController ("master-system", _("Control Pad"));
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

        add_controller (controller);

        // light phaser

        controller = new PlatformController (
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

        add_controller (controller);

        // global

        global_controller = new PlatformController ("master-system-builtin", _("Built-in"));
        global_controller.add_section ("system");

        var pause_button = new ButtonControl ("pause", _("Pause Button"));
        pause_button.activate.connect ((runner, player, pressed) => {
            set_pause_button_pressed (runner, pressed);
        });
        global_controller.add_control ("system", pause_button);

        default_controller = "master-system";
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

    private void set_pause_button_pressed (Runner runner, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->master_system.pause_button = pressed;
        });
    }
}
