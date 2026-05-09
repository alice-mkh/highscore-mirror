// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.NeoGeoPocket.ControllerSet : PlatformControllerSet {
    public ControllerSet (Game? game, Region region) {
        Object (game: game, region: region);
    }

    construct {
        platform = NEO_GEO_POCKET;
        var controller = new PlatformController (
            game, "neo-geo-pocket", _("Neo Geo Pocket")
        );
        controller.add_sections ("joystick", "face-buttons", "menu", null);

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "joystick", _("Joystick"),
            Hs.NeoGeoPocketButton.UP,
            Hs.NeoGeoPocketButton.DOWN,
            Hs.NeoGeoPocketButton.LEFT,
            Hs.NeoGeoPocketButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "face-buttons",
            "a", _("A Button"), Hs.NeoGeoPocketButton.A,
            "b", _("B Button"), Hs.NeoGeoPocketButton.B,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "option", _("Option Button"), Hs.NeoGeoPocketButton.OPTION,
            null
        );

        var joystick = controller.get_control ("joystick") as DpadControl;
        joystick.behavior = THUMBSTICK;

        add_controller (controller);
        default_controller = "neo-geo-pocket";
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->neo_geo_pocket.buttons, button, pressed);
        });
    }
}
