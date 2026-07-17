// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/controls/controller-selector.ui")]
public class Highscore.ControllerSelector : Adw.Bin {
    public Game? game { get; set; }
    public bool has_multiple {
        get {
            if (dropdown.model == null)
                return false;

            return dropdown.model.get_n_items () > 1;
        }
    }

    public PlatformController controller {
        get {
            return dropdown.selected_item as PlatformController;
        }
        set {
            if (controller.id == value.id)
                return;

            var model = dropdown.model;
            uint n = model.get_n_items ();

            for (uint i = 0; i < n; i++) {
                var c = model.get_item (i) as PlatformController;

                if (value.id == c.id) {
                    dropdown.selected = i;
                    return;
                }
            }

            dropdown.selected = Gtk.INVALID_LIST_POSITION;
        }
    }

    [GtkChild]
    private unowned Gtk.DropDown dropdown;

    private HashTable<PlatformController, Gtk.Widget> checkmarks;

    construct {
        checkmarks = new HashTable<PlatformController, Gtk.Widget> (
            PlatformController.hash, PlatformController.equal
        );

        dropdown.model = create_model ();

        notify["game"].connect (() => {
            dropdown.model = create_model ();
            dropdown.enable_search = game == null;

            notify_property ("controller");
            notify_property ("has-multiple");
        });
    }

    private ListModel create_model () {
        if (game != null) {
            var controllers = game.platform.get_available_controllers (game);
            var model = new ListStore (typeof (PlatformController));

            foreach (var controller in controllers)
                model.append (controller);

            return model;
        }

        var platforms = PlatformRegistry.get_instance ().get_all_platforms ();
        var models = new ListStore (typeof (ListModel));

        foreach (var platform in platforms) {
            var controller_set = platform.create_controller_set (game);

            if (game == null && controller_set.platform != platform.platform)
                continue;

            var controllers = controller_set.get_controllers ();

            var controllers_model = new ListStore (typeof (PlatformController));

            foreach (var controller in controllers)
                controllers_model.append (controller);

            models.append (controllers_model);
        }

        return new Gtk.FlattenListModel (models);
    }

    [GtkCallback]
    private void notify_selected_cb () {
        var selected = dropdown.selected_item as PlatformController;

        foreach (var controller in checkmarks.get_keys ()) {
            var checkmark = checkmarks[controller];

            checkmark.opacity = (selected.id == controller.id) ? 1 : 0;
        }

        notify_property ("controller");
    }

    [GtkCallback]
    private string get_platform_name (Hs.Platform platform) {
        var registry = PlatformRegistry.get_instance ();

        return registry.get_platform (platform).name;
    }

    [GtkCallback]
    private bool get_headers_visible (Game? game) {
        return game == null;
    }

    [GtkCallback]
    private void setup_item_cb (Object object) {
        var item = object as Gtk.ListItem;
        var box = new Gtk.Box (HORIZONTAL, 6);

        var icon = new Gtk.Image ();
        icon.add_css_class ("controller-icon");
        box.append (icon);

        var label = new Gtk.Label (null) {
            xalign = 0,
            ellipsize = END,
        };
        box.append (label);

        var checkmark = new Gtk.Image.from_icon_name ("object-select-symbolic") {
            accessible_role = PRESENTATION,
        };
        box.append (checkmark);

        item.set_data<Gtk.Image> ("icon", icon);
        item.set_data<Gtk.Label> ("label", label);
        item.set_data<Gtk.Image> ("checkmark", checkmark);

        item.child = box;
    }

    [GtkCallback]
    private void bind_item_cb (Object object) {
        var item = object as Gtk.ListItem;
        var controller = item.item as PlatformController;

        var icon = item.get_data<Gtk.Image> ("icon");
        var label = item.get_data<Gtk.Label> ("label");
        var checkmark = item.get_data<Gtk.Image> ("checkmark");

        icon.icon_name = controller.icon_name;
        label.label = controller.name;

        var popup = item.child.get_ancestor (typeof (Gtk.Popover));

        if (popup != null && popup.is_ancestor (dropdown)) {
            var selected = dropdown.selected_item as PlatformController;

            checkmark.visible = true;
            checkmark.opacity = (selected.id == controller.id) ? 1 : 0;

            checkmarks[controller] = checkmark;
        } else {
            checkmark.visible = false;
        }
    }

    [GtkCallback]
    private void unbind_item_cb (Object object) {
        var item = object as Gtk.ListItem;
        var controller = item.item as PlatformController;

        var popup = item.child.get_ancestor (typeof (Gtk.Popover));

        if (popup != null && popup.is_ancestor (dropdown))
            checkmarks.remove (controller);
    }

    public void try_select_controller (string id) {
        uint n = dropdown.model.get_n_items ();

        for (int i = 0; i < n; i++) {
            var controller = dropdown.model.get_item (i) as PlatformController;

            if (controller.id == id) {
                dropdown.selected = i;
                break;
            }
        }
    }
}
