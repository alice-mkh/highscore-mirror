// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.VideoFilterModel : Object, ListModel, Gtk.SectionModel {
    private const uint N_INTERNAL = 5;

    public class Item : Object {
        public string id { get; set; }
        public string name { get; set; }

        public Item (string id, string name) {
            Object (id: id, name: name);
        }
    }

    private ListStore data;

    construct {
        var register = VideoFilterRegister.get_instance ();

        data = new ListStore (typeof (Item));

        data.append (new Item ("antialiased", _("Anti-Aliased")));
        data.append (new Item ("sharp",       _("Sharp")));
        data.append (new Item ("blurry",      _("Blurry")));
        data.append (new Item ("smooth",      _("Smooth")));
        data.append (new Item ("faithful",    _("Faithful")));

        assert (data.get_n_items () == N_INTERNAL);

        var filters = register.get_user_filters ();
        foreach (var filter in filters)
            data.append (new Item (filter.name, filter.display_name));
    }

    public Type get_item_type () {
        return typeof (Item);
    }

    public uint get_n_items () {
        return data.get_n_items ();
    }

    public Object? get_item (uint i) {
        return data.get_item (i);
    }

    public void get_section (uint position, out uint start, out uint end) {
        if (position < N_INTERNAL) {
            start = 0;
            end = N_INTERNAL;
            return;
        }

        start = N_INTERNAL;
        end = get_n_items ();
    }

    public uint find_by_id (string id) {
        uint n = get_n_items ();
        for (uint i = 0; i < n; i++) {
            var item = get_item (i) as Item;

            if (id == item.id)
                return i;
        }

        return Gtk.INVALID_LIST_POSITION;
    }
}
