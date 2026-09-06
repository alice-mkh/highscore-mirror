// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.GamepadTypeStadia : GamepadType {
    construct {
        category_id = "stadia";
        category_name = _("Stadia");

        id = "stadia";
        name = _("Stadia Controller");

        set_dpad (_("Direction Pad"));

        add_button (SOUTH, "A", "a");
        add_button (EAST,  "B", "b");
        add_button (WEST,  "X", "x");
        add_button (NORTH, "Y", "y");

        add_button (SELECT, _("Options"), "stadia-options");
        add_button (START,  _("Menu"),    "stadia-menu");

        add_button (L, "L1", "l1");
        add_button (R, "R1", "r1");

        add_trigger (LEFT,  "L2", "l2");
        add_trigger (RIGHT, "R2", "r2");

        add_button (L3, "L3");
        add_button (R3, "R3");

        add_button (HOME, _("Stadia"), "home");

        add_button (MISC1, _("Assistant"), "stadia-assistant");
        add_button (MISC2, _("Capture"),   "stadia-capture");

        add_stick (LEFT,  _("Left Stick"),  "left");
        add_stick (RIGHT, _("Right Stick"), "right");

        select_position = TOP_LEFT;
        misc1_position = TOP_LEFT;
        start_position = TOP_RIGHT;
        misc2_position = TOP_RIGHT;
    }

    public static GamepadType[] get_types () {
        return {
            new GamepadTypeStadia (),
        };
    }
}
