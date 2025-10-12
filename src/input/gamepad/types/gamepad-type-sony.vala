// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadTypeSony : GamepadType {
    public enum Model {
        DUALSHOCK_4,
        DUALSENSE,
    }

    public Model model { get; construct; }

    public GamepadTypeSony (Model model) {
        Object (model: model);
    }

    construct {
        category_id = "sony";
        category_name = _("Sony");

        if (model == DUALSHOCK_4) {
            id = "dualshock4";
            name = _("DualShock 4");
        } else {
            id = "dualsense";
            name = _("DualSense");
        }

        set_dpad (_("Directional Pad"));

        add_button (EAST,  "@PS_CIRCLE@",   "circle");
        add_button (SOUTH, "@PS_X@",        "cross");
        add_button (NORTH, "@PS_TRIANGLE@", "triangle");
        add_button (WEST,  "@PS_SQUARE@",   "square");

        if (model == DUALSHOCK_4) {
            add_button (SELECT, _("Share"),   "ps4-share");
            add_button (START,  _("Options"), "ps4-options");
        } else {
            add_button (SELECT, _("Share"),   "ps5-share");
            add_button (START,  _("Options"), "ps5-options");
        }

        add_button (L, _("L1"), "l1");
        add_button (R, _("R1"), "r1");

        add_trigger (LEFT,  _("L2"), "l2");
        add_trigger (RIGHT, _("R2"), "r2");

        add_button (L3, _("L3"));
        add_button (R3, _("R3"));

        add_button (HOME, _("PlayStation"), "home");

        add_stick (LEFT,  _("Left Stick"));
        add_stick (RIGHT, _("Right Stick"));

        select_position = TOP_LEFT;
        start_position = TOP_RIGHT;

        if (model == DUALSHOCK_4) {
            // Translators: Up until PS5 PlayStation controllers used the ⭕ button
            // as select and the ❌ button as cancel in Japan, and the other way
            // around in the rest of the world. This string can be "circle" if the
            // ⭕ button should be used as select (Japan) or "cross" if ❌ is
            // select. Other values are unsupported.
            var playstation_select = _("cross");

            if (playstation_select == "cross")
                east_is_select = false;
            else if (playstation_select == "circle")
                east_is_select = true;
            else
                error ("Unsupported DualShock 4 select button value");
        }
    }

    public static GamepadType[] get_types () {
        return {
            new GamepadTypeSony (DUALSHOCK_4),
            new GamepadTypeSony (DUALSENSE),
        };
    }
}
