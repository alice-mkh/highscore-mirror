// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/preferences-dialog.ui")]
public class Highscore.PreferencesDialog : Adw.Dialog {
    [GtkChild]
    private unowned Adw.Sidebar sidebar;
    [GtkChild]
    private unowned Adw.NavigationSplitView split_view;
    [GtkChild]
    private unowned Adw.NavigationView sidebar_nav_view;
    [GtkChild]
    private unowned Adw.NavigationView content_nav_view;

    private Adw.SpringAnimation width_animation;

    construct {
        width_animation = new Adw.SpringAnimation (
            this, 0, 1,
            // Same as what AdwNavigationView is using
            new Adw.SpringParams (1, 1, 1000),
            new Adw.PropertyAnimationTarget (this, "content-width")
        );

        var item = sidebar.get_item (0) as PreferencesSidebarItem;

        content_nav_view.push (item.create_page ());

        content_nav_view.notify["visible-page"].connect (resize_cb);
    }

    static construct {
        typeof (PreferencesBackupRestorePage).ensure ();
        typeof (ControlsDialog).ensure ();
        typeof (PreferencesCoresPage).ensure ();
        typeof (PreferencesFirmwarePage).ensure ();
        typeof (PreferencesGeneralPage).ensure ();
        typeof (PreferencesInputPage).ensure ();
        typeof (PreferencesPerformancePage).ensure ();
        typeof (PreferencesVideoPage).ensure ();

        typeof (ControlsSidebar).ensure ();

        install_action ("sidebar.activate", null, widget => {
            var self = widget as PreferencesDialog;

            self.split_view.show_content = true;
        });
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
        var item = sidebar.selected_item as PreferencesSidebarItem;

        var root = content_nav_view.navigation_stack.get_item (0) as Adw.NavigationPage;

        assert (root != null);

        if (root.get_type () == item.page_type) {
            if (item.subpage_type != Type.NONE) {
                var subpage = item.create_subpage (root);

                sidebar.bind_property ("mode", subpage, "mode", SYNC_CREATE);

                sidebar_nav_view.push (subpage);
            } else {
                split_view.show_content = true;
            }

            content_nav_view.pop_to_page (root);

            return;
        }

        var content = item.create_page ();

        if (item.subpage_type != Type.NONE) {
            var subpage = item.create_subpage (content);

            sidebar.bind_property ("mode", subpage, "mode", SYNC_CREATE);

            sidebar_nav_view.push (subpage);
        } else {
            split_view.show_content = true;
        }

        content_nav_view.replace ({ content });
    }

    private void resize_cb () {
        int width;

        if (content_nav_view.visible_page is ControlsDialog)
            width = 1100;
        else
            width = 960;

        if (width == content_width)
            return;

        width_animation.pause ();
        width_animation.value_from = content_width;
        width_animation.value_to = width;
        width_animation.play ();
    }
}
