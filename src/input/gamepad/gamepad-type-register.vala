// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadTypeRegister : Object {
    private static GamepadTypeRegister? instance;

    private GamepadType unknown;

    private HashTable<string, GamepadType> id_to_type;

    private GamepadTypeRegister () {}

    private inline void add_type (GamepadType type) {
        id_to_type[type.id] = type;
    }

    construct {
        id_to_type = new HashTable<string, GamepadType> (str_hash, str_equal);

        unknown = new GamepadTypeUnknown ();

        add_type (unknown);
        add_type (new GamepadTypeXbox (XBOX_360));
        add_type (new GamepadTypeXbox (XBOX_ONE));
        add_type (new GamepadTypeXbox (XBOX_SERIES_SX));
        add_type (new GamepadTypeSony (DUALSHOCK_4));
        add_type (new GamepadTypeSony (DUALSENSE));
        add_type (new GamepadType8BitDo (N64));
        add_type (new GamepadType8BitDo (M30));
        add_type (new GamepadType8BitDo (NEOGEO));
        add_type (new GamepadType8BitDo (MICRO));
        add_type (new GamepadType8BitDo (SN30_PRO));
        add_type (new GamepadType8BitDo (SN30_PRO_XBOX));
        add_type (new GamepadType8BitDo (PRO_2));
        add_type (new GamepadTypeSteamDeck ());
        add_type (new GamepadTypeSwitchPro ());
        add_type (new GamepadTypeStadia ());
    }

    public static GamepadTypeRegister get_instance () {
        if (instance == null)
            instance = new GamepadTypeRegister ();

        return instance;
    }

    public ListModel list_types () {
        var models_store = new ListStore (typeof (GamepadType));
        var unknown_store = new ListStore (typeof (GamepadType));

        foreach (var type in id_to_type.get_values ()) {
            if (type == unknown)
                unknown_store.append (unknown);
            else
                models_store.append (type);
        }

        models_store.sort ((o1, o2) => GamepadType.compare (
            o1 as GamepadType, o2 as GamepadType
        ));

        var models = new ListStore (typeof (ListStore));
        models.append (models_store);
        models.append (unknown_store);

        // We need a flatten model so we get sections
        return new Gtk.FlattenListModel (models);
    }

    public unowned GamepadType? from_id (string id) {
        return id_to_type[id];
    }

    public unowned GamepadType? detect (string name) {
        var lower = name.strip ().ascii_down ();

        if (lower.contains ("xbox") || lower.contains ("x-box")) {
            if (lower.contains ("360"))
                return from_id ("xbox-360");

            if (lower.contains ("one"))
                return from_id ("xbox-one");

            if (lower.contains ("series") ||
                lower.contains ("xbox wireless controller")) {
                return from_id ("xbox-series-sx");
            }

            return from_id ("xbox-360");
        }

        if (lower.contains ("8bitdo")) {
            if (lower.contains ("64"))
                return from_id ("8bitdo-64");

            if (lower.contains ("m30"))
                return from_id ("8bitdo-m30");

            if (lower.contains ("neogeo"))
                return from_id ("8bitdo-neogeo");

            if (lower.contains ("micro"))
                return from_id ("8bitdo-micro");

            if (lower.contains ("pro 2"))
                return from_id ("8bitdo-pro-2");

            if (lower.contains ("sn30")) {
                if (lower.contains ("android"))
                    return from_id ("8bitdo-sn30-pro-xbox");
            }

            return from_id ("8bitdo-sn30-pro");
        }

        if (lower.contains ("nintendo"))
            return from_id ("switch-pro");

        if (lower.contains ("steam deck"))
            return from_id ("steam-deck");

        if (lower.contains ("dualsense"))
            return from_id ("dualsense");

        if (lower.contains ("dualshock") ||
            lower.contains ("sony")) {
            return from_id ("dualshock4");
        }

        if (lower.contains ("stadia"))
            return from_id ("stadia");

        return null;
   }

    public unowned GamepadType get_default () {
        return unknown;
    }

    public unowned GamepadType? get_for_device_type (Manette.DeviceType device_type) {
        switch (device_type) {
            case STEAM_DECK:
                return from_id ("steam-deck");
            case GENERIC:
            default:
                return null;
        }
    }
}
