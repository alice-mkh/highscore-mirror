// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ControlsDevicesModel : Object, ListModel, Gtk.SectionModel {
    public const uint N_BUILTIN = 1;

    public class Item : Object {
        public Gamepad? gamepad { get; construct; }
        public string name { get; set; }

        public Item (Gamepad? gamepad, string? name = null) {
            Object (gamepad: gamepad, name: name);

            if (gamepad != null)
                gamepad.bind_property ("name", this, "name", SYNC_CREATE);
        }

        public string to_string () {
            if (gamepad != null)
                return gamepad.guid;

            return "keyboard";
        }
    }

    public ListModel gamepads { get; private set; }
    private ListStore items;

    construct {
        gamepads = GamepadManager.get_instance ().gamepads;
        items = new ListStore (typeof (Item));

        gamepads.items_changed.connect (model_changed);

        items.items_changed.connect ((pos, removed, added) => {
            items_changed (pos, removed, added);
        });

        items.append (new Item (null, _("Keyboard")));
        model_changed (0, 0, gamepads.get_n_items ());
    }

    ~ControlsDevicesModel () {
        gamepads.items_changed.disconnect (model_changed);
    }

    private void model_changed (uint pos, uint removed, uint added) {
        Object[] additions = {};

        for (uint i = 0; i < added; i++)
            additions += new Item (gamepads.get_item (pos + i) as Gamepad);

        items.splice (N_BUILTIN + pos, removed, additions);
    }

    public Type get_item_type () {
        return typeof (Item);
    }

    public uint get_n_items () {
        return items.get_n_items ();
    }

    public Object? get_item (uint position) {
        return items.get_item (position);
    }

    public void get_section (uint position, out uint start, out uint end) {
        if (position < N_BUILTIN) {
            start = 0;
            end = N_BUILTIN;
            return;
        }

        start = N_BUILTIN;
        end = get_n_items ();
    }

    public uint find (string str) {
        if (str == "keyboard")
            return 0;

        for (uint i = N_BUILTIN; i < get_n_items (); i++) {
            var item = get_item (i) as Item;

            if (item.gamepad.guid == str)
                return i;
        }

        return Gtk.INVALID_LIST_POSITION;
    }
}
