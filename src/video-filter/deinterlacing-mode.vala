// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.DeinterlacingMode {
    BOB,
    WEAVE,
    BLEND;

    public static DeinterlacingMode[] all () {
        return { BOB, WEAVE, BLEND };
    }

    public static DeinterlacingMode? from_string (string str) {
        if (str == "bob")
            return BOB;
        if (str == "weave")
            return WEAVE;
        if (str == "blend")
            return BLEND;
        return null;
    }

    public string to_string () {
        switch (this) {
            case BOB:
                return "bob";
            case WEAVE:
                return "weave";
            case BLEND:
                return "blend";
            default:
                assert_not_reached ();
        }
    }

    public string get_display_name () {
        switch (this) {
            case BOB:
                return _("Bob");
            case WEAVE:
                return _("Weave");
            case BLEND:
                return _("Blend");
            default:
                assert_not_reached ();
        }
    }

    public float get_height () {
        switch (this) {
            case BOB:
                return 0.5f;
            case WEAVE:
                return 1.0f;
            case BLEND:
                return 2.0f;
            default:
                assert_not_reached ();
        }
    }
}

public class Highscore.DeinterlacingModeModel : Object, ListModel, Gtk.SectionModel {
    public bool show_default { get; construct; default = false; }

    public class Item : Object {
        public bool is_default { get; private set; }
        public DeinterlacingMode deinterlacing { get; private set; }

        public string id {
            owned get {
                if (is_default)
                    return "default";

                return deinterlacing.to_string ();
            }
        }

        public string name {
            owned get {
                if (is_default)
                    return _("Use Default");

                return deinterlacing.get_display_name ();
            }
        }

        public Item (DeinterlacingMode? mode) {
            if (mode == null) {
                is_default = true;
                deinterlacing = BLEND;
            } else {
                is_default = false;
                deinterlacing = mode;
            }
        }
    }

    public Type get_item_type () {
        return typeof (Item);
    }

    public uint get_n_items () {
        return (show_default ? 1 : 0) + DeinterlacingMode.all ().length;
    }

    public Object get_item (uint position) {
        if (show_default) {
            if (position == 0)
                return new Item (null);

            position--;
        }

        var mode = (DeinterlacingMode) position;

        return new Item (mode);
    }

    public void get_section (uint position, out uint start, out uint end) {
        if (show_default && position == 0) {
            start = 0;
            end = 1;
            return;
        }

        int builtin_start = show_default ? 1 : 0;

        start = builtin_start;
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
