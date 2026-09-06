// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.GamepadTypeRegistry : Object {
    private static GamepadTypeRegistry? instance;

    private GamepadType unknown;

    private HashTable<string, GamepadType> id_to_type;
    private ListModel categories;

    private GamepadTypeRegistry () {}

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

    public static GamepadTypeRegistry get_instance () {
        if (unlikely (instance == null))
            instance = new GamepadTypeRegistry ();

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

        if ("xbox" in lower || "x-box" in lower) {
            if ("360" in lower)
                return from_id ("xbox-360");

            if ("one" in lower)
                return from_id ("xbox-one");

            if ("series" in lower || "xbox wireless controller" in lower)
                return from_id ("xbox-series-sx");

            return from_id ("xbox-360");
        }

        if ("8bitdo" in lower) {
            if ("64" in lower)
                return from_id ("8bitdo-64");

            if ("m30" in lower)
                return from_id ("8bitdo-m30");

            if ("neogeo" in lower)
                return from_id ("8bitdo-neogeo");

            if ("micro" in lower)
                return from_id ("8bitdo-micro");

            if ("pro 2" in lower)
                return from_id ("8bitdo-pro-2");

            if ("sn30" in lower) {
                if ("android" in lower)
                    return from_id ("8bitdo-sn30-pro-xbox");
            }

            return from_id ("8bitdo-sn30-pro");
        }

        if ("nintendo" in lower)
            return from_id ("switch-pro");

        if ("steam deck" in lower)
            return from_id ("steam-deck");

        if ("dualsense" in lower)
            return from_id ("dualsense");

        if ("dualshock" in lower || "sony" in lower)
            return from_id ("dualshock4");

        if ("stadia" in lower)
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
