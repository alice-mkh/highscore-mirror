// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/preferences-dialog.ui")]
public class Highscore.PreferencesDialog : Adw.Dialog {
    [GtkChild]
    private unowned Adw.ToastOverlay toast_overlay;
    [GtkChild]
    private unowned Adw.Sidebar sidebar;
    [GtkChild]
    private unowned Adw.NavigationSplitView split_view;
    [GtkChild]
    private unowned Adw.NavigationView nav_view;

    construct {
        var item = sidebar.get_item (0) as PreferencesSidebarItem;

        nav_view.push (item.create_page ());
    }

    public void show_page (string name) {
        var items = sidebar.items;

        for (uint i = 0; i < items.get_n_items (); i++) {
            var item = items.get_item (i) as PreferencesSidebarItem;

            if (item.id == name) {
                sidebar.selected = item.get_index ();
                sidebar_activated_cb ();
                return;
            }
        }
    }

    public void add_toast (Adw.Toast toast) {
        toast_overlay.add_toast (toast);
    }

    public void push_page (Adw.NavigationPage page) {
        nav_view.push (page);
    }

    [GtkCallback]
    private void sidebar_activated_cb () {
        split_view.show_content = true;

        var item = sidebar.selected_item as PreferencesSidebarItem;

        nav_view.replace ({ item.create_page () });
    }
}
