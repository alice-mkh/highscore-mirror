// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/preferences-dialog.ui")]
public class Highscore.PreferencesDialog : Adw.Dialog {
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

    static construct {
        typeof (PreferencesBackupRestorePage).ensure ();
        typeof (PreferencesControlsPage).ensure ();
        typeof (PreferencesCoresPage).ensure ();
        typeof (PreferencesFirmwarePage).ensure ();
        typeof (PreferencesGeneralPage).ensure ();
        typeof (PreferencesInputPage).ensure ();
        typeof (PreferencesPerformancePage).ensure ();
        typeof (PreferencesVideoPage).ensure ();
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

    [GtkCallback]
    private void sidebar_activated_cb () {
        split_view.show_content = true;

        var item = sidebar.selected_item as PreferencesSidebarItem;

        var root = nav_view.navigation_stack.get_item (0) as Adw.NavigationPage;

        assert (root != null);

        if (root.get_type () == item.page_type) {
            nav_view.pop_to_page (root);
            return;
        }

        nav_view.replace ({ item.create_page () });
    }
}
