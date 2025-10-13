// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadTypeRegister : Object {
    private static GamepadTypeRegister? instance;

    private GamepadType unknown;

    private HashTable<string, GamepadType> id_to_type;
    private ListModel categories;

    private GamepadTypeRegister () {}

    private ListModel to_model (GamepadType[] types) {
        var model = new ListStore (typeof (GamepadType));

        foreach (var type in types) {
            id_to_type[type.id] = type;
            model.append (type);
        }

        model.sort ((o1, o2) => GamepadType.compare (
            o1 as GamepadType, o2 as GamepadType
        ));

        return model;
    }

    construct {
        id_to_type = new HashTable<string, GamepadType> (str_hash, str_equal);

        var model = new ListStore (typeof (ListModel));

        unknown = new GamepadTypeUnknown ();

        model.append (to_model (GamepadTypeXbox.get_types ()));
        model.append (to_model (GamepadTypeSony.get_types ()));
        model.append (to_model (GamepadType8BitDo.get_types ()));
        model.append (to_model (GamepadTypeSteamDeck.get_types ()));
        model.append (to_model (GamepadTypeSwitchPro.get_types ()));
        model.append (to_model (GamepadTypeStadia.get_types ()));

        model.sort ((o1, o2) => {
            var model1 = o1 as ListModel;
            var model2 = o2 as ListModel;

            var type1 = model1.get_item (0) as GamepadType;
            var type2 = model2.get_item (0) as GamepadType;

            return GamepadType.compare_category (type1, type2);
        });

        model.append (to_model ({ unknown }));

        categories = model;
    }

    public static GamepadTypeRegister get_instance () {
        if (instance == null)
            instance = new GamepadTypeRegister ();

        return instance;
    }

    public ListModel list_types () {
        return new Gtk.FlattenListModel (categories);

    }

    public ListModel list_categories () {
        return categories;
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
