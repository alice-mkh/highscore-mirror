// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadTypeXBoxOne : GamepadType {
    public GamepadTypeXBoxOne () {
        Object (id: "xbox-one", name: _("XBox One"));
    }

    construct {
        set_dpad (_("Directional Pad"));

        add_button (SOUTH, _("A"), "a");
        add_button (EAST,  _("B"), "b");
        add_button (WEST,  _("X"), "x");
        add_button (NORTH, _("Y"), "y");

        add_button (SELECT, _("View"), "xbox-view");
        add_button (START,  _("Menu"), "xbox-menu");

        add_button (L, _("LB"), "lb");
        add_button (R, _("RB"), "rb");

        add_trigger (LEFT,  _("LT"), "lt");
        add_trigger (RIGHT, _("RT"), "rt");

        add_button (L3, _("LS"));
        add_button (R3, _("RS"));

        add_button (HOME, _("XBox"), "home");

        add_stick (LEFT,  _("Left Stick"));
        add_stick (RIGHT, _("Right Stick"));

        left_stick_above_dpad = true;
    }
}
