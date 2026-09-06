// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.GamepadTypeSwitchPro : GamepadType {
    construct {
        category_id = "nintendo";
        category_name = _("Nintendo");

        id = "switch-pro";
        name = _("Switch Pro Controller");

        set_dpad (_("Control Pad"));

        add_button (EAST,  "A", "a");
        add_button (SOUTH, "B", "b");
        add_button (NORTH, "X", "x");
        add_button (WEST,  "Y", "y");

        add_button (SELECT, "-", "minus");
        add_button (START,  "+", "plus");

        add_button (L, "L", "l");
        add_button (R, "R", "r");

        add_trigger (LEFT,  "ZL", "zl");
        add_trigger (RIGHT, "ZR", "zr");

        add_button (L3, _("Left Stick"));
        add_button (R3, _("Right Stick"));

        add_button (HOME, _("Home"), "home");

        add_stick (LEFT,  _("Left Stick"),  "left");
        add_stick (RIGHT, _("Right Stick"), "right");

        east_is_select = true;
        left_stick_above_dpad = true;
        home_position = BOTTOM_RIGHT;
    }

    public static GamepadType[] get_types () {
        return {
            new GamepadTypeSwitchPro (),
        };
    }
}
