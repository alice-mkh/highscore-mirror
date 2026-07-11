// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/preferences-dialog.ui")]
public class Highscore.PreferencesDialog : Adw.Dialog {
    [GtkChild]
    private unowned Adw.Sidebar sidebar;
    [GtkChild]
    private unowned Adw.NavigationSplitView split_view;
    [GtkChild]
    private unowned Adw.NavigationView nav_view;

    private bool _icons_only;
    public bool icons_only {
        get { return _icons_only; }
        set {
            if (icons_only == value)
                return;

            _icons_only = value;

            update_icon_only_sidebar ();
        }
    }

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

        icons_only = item.wide;
    }

    [GtkCallback]
    private void sidebar_mode_changed_cb () {
        update_icon_only_sidebar ();
    }

    // HACK: Don't try this at home. We could have this cleanly in AdwSidebar directly
    private void update_icon_only_sidebar () {
        if (sidebar.mode != SIDEBAR)
            return;

        var list = sidebar.get_first_child ().get_first_child ().get_first_child ();

        if (!(list is Gtk.ListBox))
            return;

        var listbox = list as Gtk.ListBox;

        for (int i = 0; true; i++) {
            var row = listbox.get_row_at_index (i);
            if (row == null)
                break;

            var box = row.get_first_child ();
            var image = box.get_first_child ();
            var labels = image.get_next_sibling ();

            if (icons_only) {
                image.hexpand = true;
                image.halign = CENTER;
                labels.visible = false;
            } else {
                image.hexpand = false;
                image.halign = FILL;
                labels.visible = true;
            }
        }

        var items = sidebar.get_items ();
        uint n = items.get_n_items ();

        for (uint i = 0; i < n; i++) {
            var item = items.get_item (i) as Adw.SidebarItem;

            if (icons_only)
                item.tooltip = item.title;
            else
                item.tooltip = null;
        }

        if (icons_only) {
            split_view.min_sidebar_width = 0;
            split_view.sidebar_width_fraction = 0;
        } else {
            split_view.min_sidebar_width = 180;
            split_view.sidebar_width_fraction = 0.25;
        }
    }
}
