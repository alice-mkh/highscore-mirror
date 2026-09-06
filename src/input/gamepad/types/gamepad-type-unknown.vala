// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.GamepadTypeUnknown : GamepadType {
    construct {
        category_id = "generic";
        category_name = _("Generic");

        id = "unknown";
        name = _("Unknown");

        set_dpad (_("D-Pad"));

        add_button (NORTH, _("Top"), "top");
        add_button (WEST,  _("Left"),  "left");
        add_button (SOUTH, _("Bottom"), "bottom");
        add_button (EAST,  _("Right"),  "right");

        add_button (SELECT, _("Select"), "select");
        add_button (START,  _("Start"),  "start");

        add_button (L, _("Left Shoulder"),  "left-shoulder");
        add_button (R, _("Right Shoulder"), "right-shoulder");

        add_trigger (LEFT,  _("Left"));
        add_trigger (RIGHT, _("Right"));

        add_button (L3, _("Left Stick"));
        add_button (R3, _("Right Stick"));

        add_button (HOME, _("Home"), "home");

        add_stick (LEFT,  _("Left Stick"),  "left");
        add_stick (RIGHT, _("Right Stick"), "right");
    }
}
