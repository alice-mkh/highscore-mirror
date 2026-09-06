// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.ToggleMultiSelection : Object, ListModel, Gtk.SelectionModel, Gtk.SectionModel {
    private bool _selection_mode;
    public bool selection_mode {
        get { return _selection_mode; }
        set {
            if (selection_mode == value)
                return;

            if (value)
                multi_selection.unselect_all ();

            _selection_mode = value;

            selection_changed (0, get_n_items ());
        }
    }

    private ListModel? _model;
    public ListModel? model {
        get { return _model; }
        set {
            if (model == value)
                return;

            uint old_items = get_n_items ();

            if (model != null) {
                model.items_changed.disconnect (items_changed_cb);

                if (model is Gtk.SectionModel) {
                    var section_model = model as Gtk.SectionModel;

                    section_model.sections_changed.disconnect (sections_changed);
                }
            }

            _model = value;

            if (model != null) {
                model.items_changed.connect (items_changed_cb);

                if (model is Gtk.SectionModel) {
                    var section_model = model as Gtk.SectionModel;

                    section_model.sections_changed.connect (sections_changed);
                }
            }

            if (old_items != n_items)
                notify_property ("n-items");
        }
    }

    public Type item_type {
        get { return get_item_type (); }
    }

    public uint n_items {
        get { return get_n_items (); }
    }

    public uint selected {
        get { return single_selection.selected; }
        set {
            single_selection.selected = value;
        }
    }

    public Object selected_item {
        get { return single_selection.selected_item; }
    }

    private Gtk.SingleSelection single_selection;
    private Gtk.MultiSelection multi_selection;

    public ToggleMultiSelection (ListModel model) {
        Object (model: model);
    }

    construct {
        single_selection = new Gtk.SingleSelection (model) {
            autoselect = false,
            can_unselect = true,
        };
        bind_property ("model", single_selection, "model", DEFAULT);
        single_selection.selection_changed.connect (selection_changed_cb);

        single_selection.notify["selected"].connect (() => {
            notify_property ("selected");
        });

        single_selection.notify["selected-item"].connect (() => {
            notify_property ("selected-item");
        });

        multi_selection = new Gtk.MultiSelection (model);
        bind_property ("model", multi_selection, "model", DEFAULT);
        multi_selection.selection_changed.connect (selection_changed_cb);
    }

    public Type get_item_type () {
        return typeof (Object);
    }

    public uint get_n_items () {
        if (model == null)
            return 0;

        return model.get_n_items ();
    }

    public Object? get_item (uint position) {
        if (model == null)
            return null;

        return model.get_item (position);
    }

    public void get_section (uint position, out uint start, out uint end) {
        if (model != null && model is Gtk.SectionModel) {
            var section_model = model as Gtk.SectionModel;

            section_model.get_section (position, out start, out end);
            return;
        }

        start = 0;
        end = get_n_items ();
    }

    private inline Gtk.SelectionModel get_current () {
        if (selection_mode)
            return multi_selection;
        else
            return single_selection;
    }

    public bool is_selected (uint position) {
        return get_current ().is_selected (position);
    }

    public Gtk.Bitset get_selection_in_range (uint pos, uint n_items) {
        return get_current ().get_selection_in_range (pos, n_items);
    }

    public bool select_all () {
        return get_current ().select_all ();
    }

    public bool select_item (uint position, bool unselect_rest) {
        return get_current ().select_item (position, unselect_rest);
    }

    public bool select_range (uint position, uint n_items, bool unselect_rest) {
        return get_current ().select_range (position, n_items, unselect_rest);
    }

    public bool unselect_all () {
        return get_current ().unselect_all ();
    }

    public bool unselect_item (uint position) {
        return get_current ().unselect_item (position);
    }

    public bool unselect_range (uint position, uint n_items) {
        return get_current ().unselect_range (position, n_items);
    }

    public bool set_selection (Gtk.Bitset selected, Gtk.Bitset mask) {
        return get_current ().set_selection (selected, mask);
    }

    private void items_changed_cb (uint position, uint removed, uint added) {
        items_changed (position, removed, added);

        if (removed != added)
            notify_property ("n-items");
    }

    private void selection_changed_cb (Gtk.SelectionModel m, uint position, uint n_items) {
        if (m != get_current ())
            return;

        selection_changed (position, n_items);
    }
}
