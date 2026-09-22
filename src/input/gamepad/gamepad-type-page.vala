// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.GamepadTypeItem : Gtk.FlowBoxChild {
    public GamepadType gamepad_type { get; construct; }
    public bool selected { get; set; }

    public GamepadTypeItem (GamepadType gamepad_type) {
        Object (gamepad_type: gamepad_type);
    }

    construct {
        var diagram = new GamepadDiagram () {
            gamepad_type = gamepad_type,
            height_for_width = true,
            minimum_scale = 0.5,
            natural_scale = 0.7,
            natural_size = 108,
            vexpand = true,
        };

        var title = new Gtk.Label (gamepad_type.name) {
            xalign = 0.5f,
            wrap = true,
            lines = 2,
            ellipsize = END,
        };

        var overlay = new Gtk.Overlay () {
            child = diagram,
        };

        var check = new Gtk.Image.from_icon_name ("selected-check-symbolic") {
            halign = END,
            valign = END,
        };

        bind_property ("selected", check, "visible", SYNC_CREATE);

        check.add_css_class ("selected-check");

        overlay.add_overlay (check);

        var box = new Gtk.Box (VERTICAL, 6) {
            hexpand = true,
        };

        box.add_css_class ("gamepad-type-item");

        box.append (overlay);
        box.append (title);

        child = box;
    }
}

[GtkTemplate (ui = "/app/drey/Highscore/input/gamepad/gamepad-type-page.ui")]
public class Highscore.GamepadTypePage : Adw.NavigationPage {
    public Gamepad gamepad { get; construct; }
    public GamepadType gamepad_type { get; set; }

    [GtkChild]
    private unowned Gtk.FlowBox flowbox;
    [GtkChild]
    private unowned Gtk.SearchEntry search_entry;
    [GtkChild]
    private unowned Gtk.Stack stack;

    private Gtk.StringFilter filter1;
    private Gtk.StringFilter filter2;

    private ListModel model;

    public GamepadTypePage (Gamepad gamepad) {
        Object (gamepad: gamepad);
    }

    construct {
        var registry = GamepadTypeRegistry.get_instance ();
        var types = registry.list_types ();

        var expr1 = new Gtk.PropertyExpression (typeof (GamepadType), null, "name");
        filter1 = new Gtk.StringFilter (expr1);

        var expr2 = new Gtk.PropertyExpression (typeof (GamepadType), null, "category-name");
        filter2 = new Gtk.StringFilter (expr2);

        var filter = new Gtk.AnyFilter ();
        filter.append (filter1);
        filter.append (filter2);

        model = new Gtk.FilterListModel (types, filter);
        flowbox.bind_model (model, create_item);

        search_entry.set_key_capture_widget (this);

        notify["gamepad-type"].connect (update_checks);

        update_checks ();
    }

    private Gtk.Widget create_item (Object item) {
        var type = item as GamepadType;

        return new GamepadTypeItem (type);
    }

    private void update_checks () {
        int i = 0;

        while (true) {
            var child = flowbox.get_child_at_index (i++);
            if (child == null)
                break;

            var item = child as GamepadTypeItem;

            item.selected = (item.gamepad_type == gamepad_type);
        }
    }

    [GtkCallback]
    private void search_changed_cb () {
        filter1.search = search_entry.text;
        filter2.search = search_entry.text;

        stack.visible_child_name = (model.get_n_items () > 0) ? "flowbox" : "empty";
    }

    [GtkCallback]
    private void stop_search_cb () {
        search_entry.text = "";
    }

    [GtkCallback]
    private void activate_search_cb () {
        var child = flowbox.get_child_at_index (0);
        if (child == null)
            return;

        flowbox.select_child (child);
        child.grab_focus ();
        child.activate ();
    }

    [GtkCallback]
    private void child_activated_cb (Gtk.FlowBoxChild child) {
        var item = child as GamepadTypeItem;

        gamepad_type = item.gamepad_type;
    }
}
