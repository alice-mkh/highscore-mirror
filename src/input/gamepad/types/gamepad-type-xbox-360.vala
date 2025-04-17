// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadTypeXBox360 : GamepadType {
    public GamepadTypeXBox360 () {
        Object (id: "xbox-360", name: _("XBox 360"));
    }

    construct {
        set_dpad (_("Directional Pad"));

        add_button (SOUTH, _("A"), "a");
        add_button (EAST,  _("B"), "b");
        add_button (WEST,  _("X"), "x");
        add_button (NORTH, _("Y"), "y");

        add_button (SELECT, _("Back"),  "xbox-back");
        add_button (START,  _("Start"), "xbox-start");

        add_button (L, _("LB"), "lb");
        add_button (R, _("RB"), "rb");

        add_trigger (LEFT,  _("LT"), "lt");
        add_trigger (RIGHT, _("RT"), "rt");

        add_button (L3, _("L"));
        add_button (R3, _("R"));

        add_button (HOME, _("XBox Guide"), "home");

        add_stick (LEFT,  _("Left Stick"));
        add_stick (RIGHT, _("Right Stick"));

        left_stick_above_dpad = true;
    }
}
