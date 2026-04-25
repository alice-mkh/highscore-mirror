// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.VirtualBoy.ControllerSet : PlatformControllerSet {
    public ControllerSet (Game? game, Region region) {
        Object (game: game, region: region);
    }

    construct {
        platform = VIRTUAL_BOY;

        var controller = new PlatformController (
            game, "virtual-boy", _("Virtual Boy")
        );
        controller.add_sections (
            "ldpad", "rdpad", "face-buttons", "shoulder-buttons", "menu", null
        );

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "ldpad", _("Left Control Pad"),
            Hs.VirtualBoyButton.L_UP,
            Hs.VirtualBoyButton.L_DOWN,
            Hs.VirtualBoyButton.L_LEFT,
            Hs.VirtualBoyButton.L_RIGHT
        );
        ControlHelpers.add_dpad (
            controller, set_pressed,
            "rdpad", _("Right Control Pad"),
            Hs.VirtualBoyButton.R_UP,
            Hs.VirtualBoyButton.R_DOWN,
            Hs.VirtualBoyButton.R_LEFT,
            Hs.VirtualBoyButton.R_RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "face-buttons",
            "a", _("A Button"), Hs.VirtualBoyButton.A,
            "b", _("B Button"), Hs.VirtualBoyButton.B,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "shoulder-buttons",
            "l", _("L Button"), Hs.VirtualBoyButton.L,
            "r", _("R Button"), Hs.VirtualBoyButton.R,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "select", _("Select"), Hs.VirtualBoyButton.SELECT,
            "start",  _("Start"),  Hs.VirtualBoyButton.START,
            null
        );

        controller.get_control ("a").color = RED;
        controller.get_control ("b").color = RED;

        add_controller (controller);
        default_controller = "virtual-boy";
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->virtual_boy.buttons, button, pressed);
        });
    }
}
