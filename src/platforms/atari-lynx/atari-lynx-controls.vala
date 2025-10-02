// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.AtariLynx.Controls : PlatformControls {
    construct {
        platform = ATARI_LYNX;

        var controller = new PlatformController ("atari-lynx", _("Atari Lynx"));
        controller.add_sections ("joypad", "face-buttons", "menu", null);

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "joypad", _("Joypad"),
            Hs.AtariLynxButton.UP,
            Hs.AtariLynxButton.DOWN,
            Hs.AtariLynxButton.LEFT,
            Hs.AtariLynxButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "face-buttons",
            "a", _("A Button"), Hs.AtariLynxButton.A,
            "b", _("B Button"), Hs.AtariLynxButton.B,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "option1", _("Option 1"), Hs.AtariLynxButton.OPTION1,
            "option2", _("Option 2"), Hs.AtariLynxButton.OPTION2,
            "pause",   _("Pause"),    Hs.AtariLynxButton.PAUSE,
            null
        );

        add_controller (controller);

        default_controller = "atari-lynx";
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->atari_lynx.buttons, button, pressed);
        });
    }
}
