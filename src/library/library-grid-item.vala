// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/library/library-grid-item.ui")]
public class Highscore.LibraryGridItem : Adw.Bin {
    [GtkChild]
    private unowned Gtk.PopoverMenu menu;
    [GtkChild]
    private unowned GameCover cover;

    public Game game { get; set; }
    public uint position { get; set; }

    static construct {
        install_action ("game.open-in-new-window", null, widget => {
            var self = widget as LibraryGridItem;
            self.open_in_new_window ();
        });

        install_action ("game.remove-from-recent", null, widget => {
            var self = widget as LibraryGridItem;
            self.remove_from_recent ();
        });

        install_action ("game.star", null, widget => {
            var self = widget as LibraryGridItem;
            self.star ();
        });

        install_action ("game.unstar", null, widget => {
            var self = widget as LibraryGridItem;
            self.unstar ();
        });

        install_action ("game.move-to-trash", null, widget => {
            var self = widget as LibraryGridItem;
            self.move_to_trash ();
        });

        install_action ("game.properties", null, widget => {
            var self = widget as LibraryGridItem;
            self.open_properties ();
        });

        set_css_name ("library-grid-item");

        typeof (GameCover).ensure ();
    }

    private void open_in_new_window () {
        var app = GLib.Application.get_default () as Application;

        app.run_game_standalone.begin (game);
    }

    private void remove_from_recent () {
        Idle.add_once (() => {
            var library_page = get_ancestor (typeof (LibraryPage)) as LibraryPage;
            library_page.remove_from_recent.begin (game, position);
        });
    }

    private void move_to_trash () {
        Idle.add_once (() => {
            var library_page = get_ancestor (typeof (LibraryPage)) as LibraryPage;
            library_page.move_to_trash.begin (game, position);
        });
    }

    private void star () {
        Idle.add_once (() => {
            var library_page = get_ancestor (typeof (LibraryPage)) as LibraryPage;
            library_page.star_game.begin (game, position);
        });
    }

    private void unstar () {
        Idle.add_once (() => {
            var library_page = get_ancestor (typeof (LibraryPage)) as LibraryPage;
            library_page.unstar_game.begin (game, position);
        });
    }

    private void open_properties () {
        new PropertiesDialog (game).present (this);
    }

    [GtkCallback]
    private void click_released_cb (Gtk.GestureClick gesture, int n_press, double x, double y) {
        var library_page = get_ancestor (typeof (LibraryPage)) as LibraryPage;
        library_page.activate_game (game, cover);
    }

    [GtkCallback]
    private void setup_menu_cb () {
        if (!menu.visible)
            return;

        var library_page = get_ancestor (typeof (LibraryPage)) as LibraryPage;
        bool is_recent = library_page.current_view_type == RECENT;

        action_set_enabled ("game.remove-from-recent", is_recent);

        var app = GLib.Application.get_default () as Application;
        var window = app.get_window_for_game (game);

        action_set_enabled ("game.move-to-trash", window == null);
        action_set_enabled ("game.star", !game.starred);
        action_set_enabled ("game.unstar", game.starred);
    }

    public Gtk.Widget get_cover () {
        return cover;
    }
}
