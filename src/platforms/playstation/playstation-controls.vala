// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlayStation.Controls : PlatformControls {
    construct {
        n_players = Hs.PLAYSTATION_MAX_PLAYERS;

        var controller = new PlatformController ("pad", _("Pad"));
        ControlHelpers.add_dpad (
            controller, set_pressed,
            "dpad", _("D-pad"),
            Hs.PlayStationButton.UP,
            Hs.PlayStationButton.DOWN,
            Hs.PlayStationButton.LEFT,
            Hs.PlayStationButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed,
            "triangle", _("Triangle"), Hs.PlayStationButton.TRIANGLE,
            "square",   _("Square"),   Hs.PlayStationButton.SQUARE,
            "circle",   _("Circle"),   Hs.PlayStationButton.CIRCLE,
            "cross",    _("Cross"),    Hs.PlayStationButton.CROSS,
            "l1",       _("L1"),       Hs.PlayStationButton.L1,
            "l2",       _("L2"),       Hs.PlayStationButton.L2,
            "r1",       _("R1"),       Hs.PlayStationButton.R1,
            "r2",       _("R2"),       Hs.PlayStationButton.R2,
            "select",   _("Select"),   Hs.PlayStationButton.SELECT,
            "start",    _("Start"),    Hs.PlayStationButton.START,
            null
        );

        var kbd_mapping = new PlatformKeyboardMapping ();
        kbd_mapping.map (Linux.Input.KEY_UP,        "dpad:up");
        kbd_mapping.map (Linux.Input.KEY_DOWN,      "dpad:down");
        kbd_mapping.map (Linux.Input.KEY_LEFT,      "dpad:left");
        kbd_mapping.map (Linux.Input.KEY_RIGHT,     "dpad:right");
        kbd_mapping.map (Linux.Input.KEY_W,         "triangle");
        kbd_mapping.map (Linux.Input.KEY_A,         "square");
        kbd_mapping.map (Linux.Input.KEY_S,         "cross");
        kbd_mapping.map (Linux.Input.KEY_D,         "circle");
        kbd_mapping.map (Linux.Input.KEY_Q,         "l1");
        kbd_mapping.map (Linux.Input.KEY_E,         "r1");
        kbd_mapping.map (Linux.Input.KEY_Z,         "l2");
        kbd_mapping.map (Linux.Input.KEY_X,         "r2");
        kbd_mapping.map (Linux.Input.KEY_BACKSPACE, "select");
        kbd_mapping.map (Linux.Input.KEY_ENTER,     "start");
        controller.default_keyboard_mapping = kbd_mapping;

        var gamepad_mapping = new PlatformGamepadMapping ();
        gamepad_mapping.map_button (UP,     "dpad:up");
        gamepad_mapping.map_button (DOWN,   "dpad:down");
        gamepad_mapping.map_button (LEFT,   "dpad:left");
        gamepad_mapping.map_button (RIGHT,  "dpad:right");
        gamepad_mapping.map_button (SOUTH,  "cross");
        gamepad_mapping.map_button (EAST,   "circle");
        gamepad_mapping.map_button (WEST,   "square");
        gamepad_mapping.map_button (NORTH,  "triangle");
        gamepad_mapping.map_button (L,      "l1");
        gamepad_mapping.map_button (R,      "r1");
        gamepad_mapping.map_button (L2,     "l2");
        gamepad_mapping.map_button (R2,     "r2");
        gamepad_mapping.map_button (SELECT, "select");
        gamepad_mapping.map_button (START,  "start");
        gamepad_mapping.map_stick  (LEFT,   "dpad");
        controller.default_gamepad_mapping = gamepad_mapping;

        add_controller (controller);
        default_controller = "pad";
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->psx.pad_buttons[player], button, pressed);
        });
    }
}
