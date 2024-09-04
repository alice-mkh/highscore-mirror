// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SegaGenesis.Controls : PlatformControls {
    construct {
        n_players = Hs.SEGA_GENESIS_MAX_PLAYERS;

        var controller = new PlatformController ("pad", "");
        ControlHelpers.add_dpad (
            controller, set_pressed,
            "dpad", _("D-pad"),
            Hs.SegaGenesisButton.UP,
            Hs.SegaGenesisButton.DOWN,
            Hs.SegaGenesisButton.LEFT,
            Hs.SegaGenesisButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed,
            "a",      _("A"),      Hs.SegaGenesisButton.A,
            "b",      _("B"),      Hs.SegaGenesisButton.B,
            "c",      _("C"),      Hs.SegaGenesisButton.C,
            "x",      _("X"),      Hs.SegaGenesisButton.X,
            "y",      _("Y"),      Hs.SegaGenesisButton.Y,
            "z",      _("Z"),      Hs.SegaGenesisButton.Z,
            "start",  _("Start"),  Hs.SegaGenesisButton.START,
            "mode",   _("Mode"),   Hs.SegaGenesisButton.MODE,
            null
        );

        var kbd_mapping = new PlatformKeyboardMapping ();
        kbd_mapping.map (Linux.Input.KEY_UP,        "dpad:up");
        kbd_mapping.map (Linux.Input.KEY_DOWN,      "dpad:down");
        kbd_mapping.map (Linux.Input.KEY_LEFT,      "dpad:left");
        kbd_mapping.map (Linux.Input.KEY_RIGHT,     "dpad:right");
        kbd_mapping.map (Linux.Input.KEY_A,         "a");
        kbd_mapping.map (Linux.Input.KEY_S,         "b");
        kbd_mapping.map (Linux.Input.KEY_D,         "c");
        kbd_mapping.map (Linux.Input.KEY_Q,         "x");
        kbd_mapping.map (Linux.Input.KEY_W,         "y");
        kbd_mapping.map (Linux.Input.KEY_E,         "z");
        kbd_mapping.map (Linux.Input.KEY_ENTER,     "start");
        kbd_mapping.map (Linux.Input.KEY_BACKSPACE, "mode");
        controller.default_keyboard_mapping = kbd_mapping;

        var gamepad_mapping = new PlatformGamepadMapping ();
        gamepad_mapping.map_button (UP,     "dpad:up");
        gamepad_mapping.map_button (DOWN,   "dpad:down");
        gamepad_mapping.map_button (LEFT,   "dpad:left");
        gamepad_mapping.map_button (RIGHT,  "dpad:right");
        gamepad_mapping.map_button (WEST,   "a");
        gamepad_mapping.map_button (SOUTH,  "b");
        gamepad_mapping.map_button (EAST,   "c");
        gamepad_mapping.map_button (NORTH,  "z");
        gamepad_mapping.map_button (L,      "x");
        gamepad_mapping.map_button (R,      "y");
        gamepad_mapping.map_button (START,  "start");
        gamepad_mapping.map_button (SELECT, "mode");
        gamepad_mapping.map_stick  (LEFT,   "dpad");
        controller.default_gamepad_mapping = gamepad_mapping;

        add_controller (controller);
        default_controller = "pad";
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->sega_genesis.pad_buttons[player], button, pressed);
        });
    }
}
