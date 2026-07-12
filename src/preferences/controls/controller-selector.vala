// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/controls/controller-selector.ui")]
public class Highscore.ControllerSelector : Adw.Bin {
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

    construct {
        dropdown.model = create_model ();
    }

    private ListModel create_model () {
        var platforms = PlatformRegister.get_instance ().get_all_platforms ();

        var models = new ListStore (typeof (ListModel));

        foreach (var platform in platforms) {
            var controller_set = platform.create_controller_set (null);

            if (controller_set.platform != platform.platform)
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
        notify_property ("controller");
    }

    [GtkCallback]
    private string get_platform_name (Hs.Platform platform) {
        var register = PlatformRegister.get_instance ();

        return register.get_platform (platform).name;
    }
}
