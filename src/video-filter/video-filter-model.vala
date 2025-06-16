// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.VideoFilterModel : Object, ListModel, Gtk.SectionModel {
    private uint n_builtin;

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
    private int n_internal_filters;

    public VideoFilterCategory category { get; construct; }
    public bool show_default { get; construct; default = false; }

    public VideoFilterModel (VideoFilterCategory category, bool show_default) {
        Object (category: category, show_default: show_default);
    }

    construct {
        var register = VideoFilterRegister.get_instance ();

        data = new ListStore (typeof (Item));

        if (show_default)
            data.append (new Item ("", _("Use Default")));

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

        n_builtin = data.get_n_items () - (show_default ? 1 : 0);

        if (FILTERS in Debug.get_flags ()) {
            var internal_filters = register.get_internal_filters ();
            foreach (var filter in internal_filters)
                data.append (new Item (
                    filter.name,
                    filter.display_name,
                    filter.deinterlace,
                    filter.color_correction
                ));

            n_internal_filters = internal_filters.length;
        } else {
            n_internal_filters = 0;
        }

        var user_filters = register.get_user_filters ();
        foreach (var filter in user_filters)
            data.append (new Item (filter.name, filter.display_name, filter.deinterlace));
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
        if (show_default && position == 0) {
            start = 0;
            end = 1;
            return;
        }

        int builtin_start = show_default ? 1 : 0;

        if (position < n_builtin + builtin_start) {
            start = builtin_start;
            end = builtin_start + n_builtin;
            return;
        }

        if (position < n_internal_filters + n_builtin + builtin_start) {
            start = builtin_start + n_builtin;
            end = builtin_start + n_internal_filters + n_builtin;
            return;
        }

        start = builtin_start + n_internal_filters + n_builtin;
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
