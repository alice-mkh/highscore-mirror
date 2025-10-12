// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadTypeSteamDeck : GamepadType {
    construct {
        category_id = "steam";
        category_name = _("Steam");

        id = "steam-deck";
        name = _("Steam Deck");

        set_dpad (_("Directional Pad"));

        add_button (SOUTH, _("A"), "a");
        add_button (EAST,  _("B"), "b");
        add_button (WEST,  _("X"), "x");
        add_button (NORTH, _("Y"), "y");

        add_button (SELECT, _("View"), "steam-view");
        add_button (START,  _("Menu"), "steam-menu");

        add_button (L, _("L1"), "l1");
        add_button (R, _("R1"), "r1");

        add_trigger (LEFT,  _("L2"), "l2");
        add_trigger (RIGHT, _("R2"), "r2");

        add_button (L3, _("Left Joystick"));
        add_button (R3, _("Right Joystick"));

        add_button (L4, _("L4"), "l4");
        add_button (R4, _("R4"), "r4");
        add_button (L5, _("L5"), "l5");
        add_button (R5, _("R5"), "r5");

        // Translators: Steam button on Steam Deck
        add_button (HOME, _("Steam"), "steam-steam");

        // Translators: QAM stands for Quick Access Menu, the ••• button on Steam Deck
        add_button (MISC1, _("QAM"), "steam-qam");

        add_stick (LEFT,  _("Left Joystick"));
        add_stick (RIGHT, _("Right Joystick"));

        select_position = TOP_LEFT;
        start_position = TOP_RIGHT;
        home_position = BOTTOM_LEFT;
        misc1_position = BOTTOM_RIGHT;
    }

    public static GamepadType[] get_types () {
        return {
            new GamepadTypeSteamDeck (),
        };
    }
}
