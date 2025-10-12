// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadTypeSwitchPro : GamepadType {
    construct {
        category_id = "nintendo";
        category_name = _("Nintendo");

        id = "switch-pro";
        name = _("Switch Pro Controller");

        set_dpad (_("Control Pad"));

        add_button (EAST,  _("A"), "a");
        add_button (SOUTH, _("B"), "b");
        add_button (NORTH, _("X"), "x");
        add_button (WEST,  _("Y"), "y");

        add_button (SELECT, _("-"), "minus");
        add_button (START,  _("+"), "plus");

        add_button (L, _("L"), "l");
        add_button (R, _("R"), "r");

        add_trigger (LEFT,  _("ZL"), "zl");
        add_trigger (RIGHT, _("ZR"), "zr");

        add_button (L3, _("Left Stick"));
        add_button (R3, _("Right Stick"));

        add_button (HOME, _("Home"), "home");

        add_stick (LEFT,  _("Left Stick"));
        add_stick (RIGHT, _("Right Stick"));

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
