// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadType8BitDo : GamepadType {
    public enum Model {
        M30,
        MICRO,
        SN30_PRO,
        SN30_PRO_XBOX,
        PRO_2,
        N64,
        NEOGEO,
    }

    public Model model { get; construct; }

    public GamepadType8BitDo (Model model) {
        Object (model: model);
    }

    construct {
        category_id = "8bitdo";
        category_name = _("8BitDo");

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
            case SN30_PRO_XBOX:
                id = "8bitdo-sn30-pro-xbox";
                name = _("8BitDo SN30 Pro Xbox");
                break;
            case PRO_2:
                id = "8bitdo-pro-2";
                name = _("8BitDo Pro 2");
                break;
            case N64:
                id = "8bitdo-64";
                name = _("8BitDo 64 Controller");
                break;
            case NEOGEO:
                id = "8bitdo-neogeo";
                name = _("8BitDo NEOGEO");
                break;
            default:
                assert_not_reached ();
        }

        bool xbox = (model == SN30_PRO_XBOX);

        if (model == NEOGEO) {
            set_dpad (_("Joystick"));
            dpad_is_thumbstick = true;
        } else {
            set_dpad (_("D-Pad"));
        }

        if (model == M30) {
            add_sega_button (A, _("A"), "a");
            add_sega_button (B, _("B"), "b");
            add_sega_button (C, _("C"), "c");
            add_sega_button (X, _("X"), "x");
            add_sega_button (Y, _("Y"), "y");
            add_sega_button (Z, _("Z"), "z");
        } else if (model == N64) {
            add_nintendo_64_button (A,       _("A"),       "a");
            add_nintendo_64_button (B,       _("B"),       "b");
            add_nintendo_64_button (C_UP,    _("Up C"),    "c-up");
            add_nintendo_64_button (C_DOWN,  _("Down C"),  "c-down");
            add_nintendo_64_button (C_LEFT,  _("Left C"),  "c-left");
            add_nintendo_64_button (C_RIGHT, _("Right C"), "c-right");
        } else if (model == NEOGEO) {
            add_button (SOUTH, _("A"), "a");
            add_button (EAST,  _("B"), "b");
            add_button (WEST,  _("C"), "c");
            add_button (NORTH, _("D"), "d");
        } else if (xbox) {
            add_button (SOUTH, _("A"), "a");
            add_button (EAST,  _("B"), "b");
            add_button (WEST,  _("X"), "x");
            add_button (NORTH, _("Y"), "y");
        } else {
            add_button (EAST,  _("A"), "a");
            add_button (SOUTH, _("B"), "b");
            add_button (NORTH, _("X"), "x");
            add_button (WEST,  _("Y"), "y");
        }

        if (model == M30) {
            add_button (SELECT, _("-Select"), "minus");
            add_button (START,  _("+Start"),  "8bitdo-start");
        } else if (model == N64) {
            add_button (SELECT, _("Select"), "minus");
            add_button (START,  _("Start"),  "n64-start");
        } else if (xbox) {
            add_button (SELECT, _("View"), "xbox-view");
            add_button (START,  _("Menu"), "xbox-menu");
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
        } else if (xbox) {
            add_button (L, _("LB"), "lb");
            add_button (R, _("RB"), "rb");

            add_trigger (LEFT,  _("LT"), "lt");
            add_trigger (RIGHT, _("RT"), "rt");
        } else {
            add_button (L, _("L"), "l");
            add_button (R, _("R"), "r");

            if (model == N64) {
                add_trigger (LEFT,  _("Z (Left)"),  "z");
                add_trigger (RIGHT, _("Z (Right)"), "z");
            } else if (model != NEOGEO) {
                add_trigger (LEFT,  _("L2"), "l2");
                add_trigger (RIGHT, _("R2"), "r2");
            }
        }

        if (xbox) {
            add_button (L3, _("LS"));
            add_button (R3, _("RS"));
        } else if (model != M30 && model != MICRO) {
            add_button (L3, _("L3"));

            if (model != N64)
                add_button (R3, _("R3"));
        }

        if (model == PRO_2) {
            add_button (L4, _("P2"), "p2");
            add_button (R4, _("P1"), "p1");
        }

        if (xbox)
            add_button (HOME, _("Xbox"), "home");
        else
            add_button (HOME, _("Home"), "home");

        if (model == M30 || model == MICRO || model == NEOGEO) {
            has_sticks = false;
        } else if (model == N64) {
            add_stick (LEFT,  _("Joystick"));
        } else {
            add_stick (LEFT,  _("Left Stick"));
            add_stick (RIGHT, _("Right Stick"));
        }

        if (model == M30) {
            select_position = BOTTOM_CENTER;
            start_position = BOTTOM_CENTER;
            home_position = BOTTOM_CENTER;
            layout = SEGA;
            east_is_select = false;
        } else if (model == N64) {
            select_position = TOP_CENTER;
            start_position = TOP_CENTER;
            home_position = TOP_RIGHT;
            misc1_position = NONE;
            misc2_position = NONE;
            left_stick_above_dpad = true;
            right_stick_above_buttons = true;
            layout = NINTENDO_64;
            east_is_select = false;
        } else if (model == MICRO) {
            select_position = TOP_LEFT;
            start_position = TOP_RIGHT;
            home_position = BOTTOM_CENTER;
            east_is_select = true;
        } else if (xbox) {
            select_position = TOP_CENTER;
            start_position = TOP_CENTER;
            home_position = TOP_CENTER;
            east_is_select = false;
        } else {
            select_position = TOP_CENTER;
            start_position = TOP_CENTER;
            home_position = BOTTOM_RIGHT;
            east_is_select = true;
        }

        if (model != PRO_2 && !xbox)
            has_digital_triggers = true;
    }

    public static GamepadType[] get_types () {
        return {
            new GamepadType8BitDo (M30),
            new GamepadType8BitDo (MICRO),
            new GamepadType8BitDo (SN30_PRO),
            new GamepadType8BitDo (SN30_PRO_XBOX),
            new GamepadType8BitDo (PRO_2),
            new GamepadType8BitDo (N64),
            new GamepadType8BitDo (NEOGEO),
        };
    }
}
