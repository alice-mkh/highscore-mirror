// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadTypeRegister : Object {
    private static GamepadTypeRegister? instance;

    private GamepadType xbox_360;
    private GamepadType xbox_one;
    private GamepadType eight_bitdo_sn30_pro;
    private GamepadType eight_bitdo_pro_2;
    private GamepadType steam_deck;
    private GamepadType switch_pro;
    private GamepadType dualshock4;
    private GamepadType stadia;
    private GamepadType unknown;

    protected GamepadTypeRegister () {
    }

    construct {
        xbox_360 = new GamepadTypeXbox (XBOX_360);
        xbox_one = new GamepadTypeXbox (XBOX_ONE);
        eight_bitdo_sn30_pro = new GamepadType8BitDo (SN30_PRO);
        eight_bitdo_pro_2 = new GamepadType8BitDo (PRO_2);
        steam_deck = new GamepadTypeSteamDeck ();
        switch_pro = new GamepadTypeSwitchPro ();
        dualshock4 = new GamepadTypeDualShock4 ();
        stadia = new GamepadTypeStadia ();
        unknown = new GamepadTypeUnknown ();
    }

    public static GamepadTypeRegister get_instance () {
        if (instance == null)
            instance = new GamepadTypeRegister ();

        return instance;
    }

    public ListStore list_types () {
        var store = new ListStore (typeof (GamepadType));

        store.append (xbox_360);
        store.append (xbox_one);
        store.append (eight_bitdo_sn30_pro);
        store.append (eight_bitdo_pro_2);
        store.append (steam_deck);
        store.append (switch_pro);
        store.append (dualshock4);
        store.append (stadia);
        store.append (unknown);

        return store;
    }

    public GamepadType? from_id (string id) {
        var store = list_types ();
        for (uint i = 0; i < store.get_n_items (); i++) {
            var t = store.get_item (i) as GamepadType;

            if (t.id == id)
                return t;
        }

        return null;
    }

    public unowned GamepadType? detect (string name) {
        var lower = name.strip ().ascii_down ();

        if (lower.contains ("xbox")) {
            if (lower.contains ("360"))
                return xbox_360;

            if (lower.contains ("one"))
                return xbox_one;

            return xbox_360;
        }

        if (lower.contains ("8bitdo")) {
            if (lower.contains ("pro 2"))
                return eight_bitdo_pro_2;

            return eight_bitdo_sn30_pro;
        }

        if (lower.contains ("nintendo"))
            return switch_pro;

        if (lower.contains ("steam deck"))
            return steam_deck;

        if (lower.contains ("dualshock") ||
            lower.contains ("sony") ||
            lower.contains ("dualsense")) {
            return dualshock4;
        }

        if (lower.contains ("stadia"))
            return stadia;

        return null;
   }

    public unowned GamepadType get_default () {
        return unknown;
    }

    public unowned GamepadType? get_for_device_type (Manette.DeviceType device_type) {
        switch (device_type) {
            case STEAM_DECK:
                return steam_deck;
            case GENERIC:
            default:
                return null;
        }
    }
}
