// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.VideoFilterModel : Object, ListModel, Gtk.SectionModel {
    public class Item : Object {
        public string id { get; set; }
        public string name { get; set; }
        public bool supports_deinterlacing { get; set; }
        public bool supports_color_correction { get; set; }

        public Item (
            string id,
            string name,
            bool supports_deinterlacing = true,
            bool supports_color_correction = true
        ) {
            Object (
                id: id,
                name: name,
                supports_deinterlacing: supports_deinterlacing,
                supports_color_correction: supports_color_correction
            );
        }
    }

    private ListStore data;
    private uint n_builtin_filters;
    private uint n_internal_filters;

    public VideoFilterCategory category { get; construct; }

    public VideoFilterModel (VideoFilterCategory category) {
        Object (category: category);
    }

    construct {
        var register = VideoFilterRegister.get_instance ();

        data = new ListStore (typeof (Item));

        data.append (new Item ("antialiased", _("Anti-Aliased")));
        data.append (new Item ("sharp",       _("Sharp")));
        data.append (new Item ("blurry",      _("Blurry")));
        data.append (new Item ("smooth",      _("Smooth")));

        if (category == HANDHELD)
            data.append (new Item ("lcd", _("LCD"), true, false));

        if (category == CONSOLE) {
            data.append (new Item ("composite",     _("NTSC / PAL (Composite)")));
            data.append (new Item ("rgb",           _("NTSC / PAL (RGB)")));
            data.append (new Item ("composite-crt", _("CRT (Composite)"), false));
            data.append (new Item ("rgb-crt",       _("CRT (RGB)"), false));
        }

        n_builtin_filters = data.get_n_items ();

        if (FILTERS in Debug.get_flags ()) {
            var internal_filters = register.get_internal_filters ();
            foreach (var filter in internal_filters) {
                if ((category & filter.categories) > 0) {
                    data.append (new Item (
                        filter.name,
                        filter.display_name,
                        filter.deinterlace,
                        filter.color_correction
                    ));

                    n_internal_filters++;
                }
            }
        } else {
            n_internal_filters = 0;
        }

        var user_filters = register.get_user_filters ();
        foreach (var filter in user_filters) {
            if ((category & filter.categories) > 0) {
                data.append (new Item (
                    filter.name,
                    filter.display_name,
                    filter.deinterlace,
                    filter.color_correction
                ));
            }
        }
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
        if (position < n_builtin_filters) {
            start = 0;
            end = n_builtin_filters;
            return;
        }

        if (position < n_internal_filters + n_builtin_filters) {
            start = n_builtin_filters;
            end = n_internal_filters + n_builtin_filters;
            return;
        }

        start = n_internal_filters + n_builtin_filters;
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
