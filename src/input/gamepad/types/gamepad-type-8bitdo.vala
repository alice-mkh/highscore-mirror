// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadType8BitDo : GamepadType {
    public enum Model {
        M30,
        MICRO,
        SN30_PRO,
        PRO_2,
    }

    public Model model { get; construct; }

    public GamepadType8BitDo (Model model) {
        Object (model: model);
    }

    construct {
        switch (model) {
            case M30:
                id = "8bitdo-m30";
                name = _("8BitDo M30");
                break;
            case MICRO:
                id = "8bitdo-micro";
                name = _("8BitDo Micro");
                break;
            case SN30_PRO:
                id = "8bitdo-sn30-pro";
                name = _("8BitDo SN30 Pro");
                break;
            case PRO_2:
                id = "8bitdo-pro-2";
                name = _("8BitDo Pro 2");
                break;
            default:
                assert_not_reached ();
        }

        set_dpad (_("D-Pad"));

        if (model == M30) {
            add_sega_button (A, _("A"), "a");
            add_sega_button (B, _("B"), "b");
            add_sega_button (C, _("C"), "c");
            add_sega_button (X, _("X"), "x");
            add_sega_button (Y, _("Y"), "y");
            add_sega_button (Z, _("Z"), "z");
        } else {
            add_button (EAST,  _("A"), "a");
            add_button (SOUTH, _("B"), "b");
            add_button (NORTH, _("X"), "x");
            add_button (WEST,  _("Y"), "y");
        }

        if (model == M30) {
            add_button (SELECT, _("-Select"), "minus");
            add_button (START,  _("+Start"),  "8bitdo-start");
        } else if (model == MICRO) {
            add_button (SELECT, _("-Select"), "minus");
            add_button (START,  _("+Start"),  "plus");
        } else {
            add_button (SELECT, _("-Select"), "8bitdo-select");
            add_button (START,  _("+Start"),  "8bitdo-start");
        }

        if (model == M30) {
            add_trigger (LEFT,  _("L"), "l");
            add_trigger (RIGHT, _("R"), "r");
        } else {
            add_button (L, _("L"), "l");
            add_button (R, _("R"), "r");

            add_trigger (LEFT,  _("L2"), "l2");
            add_trigger (RIGHT, _("R2"), "r2");
        }

        if (model != M30 && model != MICRO) {
            add_button (L3, _("L3"));
            add_button (R3, _("R3"));
        }

        if (model == PRO_2) {
            add_button (L4, _("P2"), "p2");
            add_button (R4, _("P1"), "p1");
        }

        add_button (HOME, _("Home"), "home");

        if (model == M30 || model == MICRO) {
            has_sticks = false;
        } else {
            add_stick (LEFT,  _("Left Stick"));
            add_stick (RIGHT, _("Right Stick"));
        }

        east_is_select = (model != M30);

        if (model == M30) {
            select_position = BOTTOM_CENTER;
            start_position = BOTTOM_CENTER;
            home_position = BOTTOM_CENTER;
            layout_type = SEGA;
        } else if (model == MICRO) {
            select_position = TOP_LEFT;
            start_position = TOP_RIGHT;
            home_position = BOTTOM_CENTER;
        } else {
            home_position = BOTTOM_RIGHT;
        }

        if (model != PRO_2)
            has_digital_triggers = true;
    }
}
