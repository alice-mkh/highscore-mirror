// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlaceholderModel : Object, ListModel, Gtk.SectionModel {
    public class Item : Object {
        public Object? object { get; construct; }
        public bool is_placeholder {
            get { return object == null; }
        }

        public Item (Object? object) {
            Object (object: object);
        }
    }

    private ListModel? _model;
    public ListModel? model {
        get { return _model; }
        set {
            if (model == value)
                return;

            uint old_n = 0, new_n = 0;

            if (model != null) {
                model.items_changed.disconnect (model_changed);

                if (model is Gtk.SectionModel) {
                    var section_model = model as Gtk.SectionModel;
                    section_model.sections_changed.disconnect (sections_changed);
                }

                old_n = model.get_n_items ();
            }

            _model = value;

            if (model != null) {
                model.items_changed.connect (model_changed);

                if (model is Gtk.SectionModel) {
                    var section_model = model as Gtk.SectionModel;
                    section_model.sections_changed.connect (sections_changed);
                }

                new_n = model.get_n_items ();
            }

            if (old_n > 0 || new_n > 0)
                model_changed (0, old_n, new_n);
        }
    }

    public bool placeholder_enabled { get; set; default = true; }

    private ListStore items;
    private Item placeholder_item;

    public PlaceholderModel (ListModel? model) {
        Object (model: model);
    }

    construct {
        items = new ListStore (typeof (Object));

        if (placeholder_enabled)
            items.append (placeholder_item = new Item (null));

        items.items_changed.connect ((pos, removed, added) => {
            items_changed (pos, removed, added);
        });

        notify["placeholder-enabled"].connect (() => {
            if (placeholder_enabled && placeholder_item == null) {
                items.insert (0, placeholder_item = new Item (null));
            } else if (placeholder_item != null) {
                placeholder_item = null;
                items.remove (0);
            }
        });
    }

    private inline uint get_offset () {
        return placeholder_enabled ? 1 : 0;
    }

    private void model_changed (uint pos, uint removed, uint added) {
        Object[] additions = {};

        for (uint i = 0; i < added; i++)
            additions += new Item (model.get_item (pos + i));

        items.splice (get_offset () + pos, removed, additions);
    }

    private void sections_changed (uint position, uint n_items) {
        sections_changed (position + get_offset (), n_items);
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
        uint offset = get_offset ();

        if (position < offset) {
            start = 0;
            end = offset;
            return;
        }

        if (model is Gtk.SectionModel) {
            var section_model = model as Gtk.SectionModel;

            section_model.get_section (position - offset, out start, out end);

            start += offset;
            end += offset;

            return;
        }

        start = offset;
        end = get_n_items ();
    }

    public uint find_item<G> (G needle, ArraySearchFunc<G, Object> search_func) {
        uint n = get_n_items ();

        for (uint i = get_offset (); i < n; i++) {
            var item = get_item (i) as Item;

            assert (item.object != null);

            if (search_func (needle, item.object))
                return i;
        }

        return Gtk.INVALID_LIST_POSITION;
    }
}
