// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadTypeStadia : GamepadType {
    construct {
        category_id = "stadia";
        category_name = _("Stadia");

        id = "stadia";
        name = _("Stadia Controller");

        set_dpad (_("Direction Pad"));

        add_button (SOUTH, _("A"), "a");
        add_button (EAST,  _("B"), "b");
        add_button (WEST,  _("X"), "x");
        add_button (NORTH, _("Y"), "y");

        add_button (SELECT, _("Options"), "stadia-options");
        add_button (START,  _("Menu"),    "stadia-menu");

        add_button (L, _("L1"), "l1");
        add_button (R, _("R1"), "r1");

        add_trigger (LEFT,  _("L2"), "l2");
        add_trigger (RIGHT, _("R2"), "r2");

        add_button (L3, _("L3"));
        add_button (R3, _("R3"));

        add_button (HOME, _("Stadia"), "home");

        add_button (MISC1, _("Assistant"), "stadia-assistant");
        add_button (MISC2, _("Capture"),   "stadia-capture");

        add_stick (LEFT,  _("Left Stick"));
        add_stick (RIGHT, _("Right Stick"));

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
