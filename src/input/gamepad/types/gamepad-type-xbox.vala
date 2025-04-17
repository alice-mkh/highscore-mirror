// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadTypeXBox : GamepadType {
    public enum XBoxModel {
        XBOX_360,
        XBOX_ONE,
    }

    public XBoxModel model { get; construct; }

    public GamepadTypeXBox (XBoxModel model) {
        Object (model: model);
    }

    construct {
        if (model == XBOX_360) {
            id = "xbox-360";
            name = _("XBox 360");
        } else {
            id = "xbox-one";
            name = _("XBox One");
        }

        set_dpad (_("Directional Pad"));

        add_button (SOUTH, _("A"), "a");
        add_button (EAST,  _("B"), "b");
        add_button (WEST,  _("X"), "x");
        add_button (NORTH, _("Y"), "y");

        if (model == XBOX_360) {
            add_button (SELECT, _("Back"),  "xbox-back");
            add_button (START,  _("Start"), "xbox-start");
        } else {
            add_button (SELECT, _("View"), "xbox-view");
            add_button (START,  _("Menu"), "xbox-menu");
        }

        add_button (L, _("LB"), "lb");
        add_button (R, _("RB"), "rb");

        add_trigger (LEFT,  _("LT"), "lt");
        add_trigger (RIGHT, _("RT"), "rt");

        if (model == XBOX_360) {
            add_button (L3, _("L"));
            add_button (R3, _("R"));
        } else {
            add_button (L3, _("LS"));
            add_button (R3, _("RS"));
        }

        add_button (
            HOME, (model == XBOX_360) ? _("XBox Guide") : _("XBox"), "home"
        );

        add_stick (LEFT,  _("Left Stick"));
        add_stick (RIGHT, _("Right Stick"));

        left_stick_above_dpad = true;
    }
}
