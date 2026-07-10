// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ControlsSidebarItem : Adw.SidebarItem {
    public PlatformController controller { get; construct; }

    public ControlsSidebarItem (PlatformController controller) {
        Object (controller: controller);
    }

    construct {
        title = controller.name;
        icon_name = controller.icon_name;
    }
}

[GtkTemplate (ui = "/app/drey/Highscore/preferences/controls/controls-sidebar.ui")]
public class Highscore.ControlsSidebar : Adw.NavigationPage {
    [GtkChild]
    private unowned Adw.Sidebar sidebar;

    public ControlsDialog content { get; construct; }

    public Adw.SidebarMode mode { get; set; }

    construct {
        var platforms = PlatformRegister.get_instance ().get_all_platforms ();

        Adw.SidebarItem? preselected = null;

        foreach (var platform in platforms) {
            var controller_set = platform.create_controller_set (null);

            if (controller_set.platform != platform.platform)
                continue;

            var controllers = controller_set.get_controllers ();

            var section = new Adw.SidebarSection () {
                title = platform.name
            };

            foreach (var controller in controllers) {
                var item = new ControlsSidebarItem (controller);
                section.append (item);

                if (content.controller != null && content.controller.id == controller.id)
                    preselected = item;
            }

            sidebar.append (section);
        }

        if (preselected != null) {
            sidebar.selected = preselected.get_index ();
        } else {
            var first_item = sidebar.get_item (0) as ControlsSidebarItem;

            content.controller = first_item.controller;
        }

        if (mode == SIDEBAR)
            activate_action ("sidebar.activate", null);
    }

    [GtkCallback]
    private void activated_cb (uint index) {
        var item = sidebar.get_item (index) as ControlsSidebarItem;

        content.controller = item.controller;

        activate_action ("sidebar.activate", null);
    }
}
