// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Sg1000.ControllerSet : PlatformControllerSet {
    public ControllerSet (Game? game, Region region) {
        Object (game: game, region: region);
    }

    construct {
        platform = SG1000;
        n_players = Hs.SG1000_MAX_PLAYERS;

        var controller = new PlatformController (
            game, "sg-1000", _("SG-1000 Joystick")
        );
        controller.add_sections ("joystick", "buttons", null);

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "joystick", _("Joystick"),
            Hs.Sg1000Button.UP,
            Hs.Sg1000Button.DOWN,
            Hs.Sg1000Button.LEFT,
            Hs.Sg1000Button.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "buttons",
            "left", _("Left Button"),  Hs.Sg1000Button.ONE,
            "right", _("Right Button"), Hs.Sg1000Button.TWO,
            null
        );

        var joystick = controller.get_control ("joystick") as DpadControl;
        joystick.behavior = THUMBSTICK;

        controller.get_control ("left").color = RED;
        controller.get_control ("right").color = RED;

        add_pause (controller);
        add_controller (controller);
        default_controller = "sg-1000";
    }

    private void add_pause (PlatformController controller) {
        controller.add_section ("system");

        var pause_button = new ButtonControl ("pause", _("Pause Button"));
        pause_button.activate.connect ((runner, player, pressed) => {
            set_pause_button_pressed (runner, pressed);
        });
        pause_button.color = RED;
        controller.add_control ("system", pause_button);
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->sg1000.pad_buttons[player], button, pressed);
        });
    }

    private void set_pause_button_pressed (Runner runner, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->sg1000.pause_button = pressed;
        });
    }
}
