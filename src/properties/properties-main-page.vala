// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/properties/properties-main-page.ui")]
public class Highscore.PropertiesMainPage : Adw.NavigationPage {
    [GtkChild]
    private unowned Gtk.Revealer title_revealer;
    [GtkChild]
    private unowned Gtk.ScrolledWindow scrolled_window;
    [GtkChild]
    private unowned Gtk.CenterBox title_box;
    [GtkChild]
    private unowned Gtk.Box main_box;

    public Game game { get; construct; }

    private uint scroll_idle_cb_id;

    public PropertiesMainPage (Game game) {
        Object (game: game);
    }

    construct {
        var platform_props = game.platform.create_properties (game);
        if (platform_props != null)
            main_box.append (platform_props);

        update_cover_cb ();

        game.cover_changed.connect (update_cover_cb);

        game.update_played_time ();

        scrolled_window.vadjustment.value_changed.connect (scroll_cb);

        scroll_cb ();
    }

    ~PropertiesMainPage () {
        game.cover_changed.disconnect (update_cover_cb);

        if (scroll_idle_cb_id > 0)
            Source.remove (scroll_idle_cb_id);
    }

    [GtkCallback]
    private string format_played_time (TimeSpan played_time) {
        return TimeUtils.format_time_span (game.played_time);
    }

    [GtkCallback]
    private bool has_played_time (TimeSpan played_time) {
        return played_time > 0;
    }

    static construct {
        install_action ("properties.preferences", null, widget => {
            var self = widget as PropertiesMainPage;

            WidgetUtils.push_page (
                self, new PropertiesPreferencesPage (self.game)
            );
        });

        install_action ("properties.controls", null, widget => {
            var self = widget as PropertiesMainPage;
            var page = new PreferencesControlsPage (self.game);

            page.layout_manager = new OverflowBinLayout () {
                xalign = 0.0f,
                yalign = 0.0f,
            };

            WidgetUtils.push_page (self, page);
        });

        install_action ("game.edit-title", null, widget => {
            var self = widget as PropertiesMainPage;
            self.edit_title.begin ();
        });

        install_action ("game.set-custom-cover", null, widget => {
            var self = widget as PropertiesMainPage;
            self.set_custom_cover.begin ();
        });

        install_action ("game.remove-custom-cover", null, widget => {
            var self = widget as PropertiesMainPage;
            self.remove_custom_cover.begin ();
        });
    }

    private async void edit_title () {
        var dialog = new Adw.AlertDialog (
            _("Edit Title"),
            _("Enter a new title for this game")
        );

        dialog.add_response ("cancel", _("_Cancel"));
        dialog.add_response ("rename", _("_Rename"));

        dialog.set_response_appearance ("rename", SUGGESTED);

        dialog.default_response = "rename";

        var initial_title = game.title;

        var group = new Adw.PreferencesGroup ();
        var entry = new Adw.EntryRow () {
            title = _("Enter Name"),
            activates_default = true,
            text = initial_title,
        };

        var reset_button = new Gtk.Button.from_icon_name ("edit-undo-symbolic") {
            tooltip_text = _("Reset title"),
            valign = CENTER,
            sensitive = initial_title != game.default_title,
            focus_on_click = false,
        };
        reset_button.add_css_class ("flat");
        entry.add_suffix (reset_button);

        reset_button.clicked.connect (() => {
            entry.text = game.default_title;
        });

        group.add (entry);

        dialog.set_response_enabled ("rename", false);

        entry.notify["text"].connect (() => {
            dialog.set_response_enabled (
                "rename", entry.text != "" && entry.text != initial_title
            );
            reset_button.sensitive = entry.text != game.default_title;
        });

        dialog.extra_child = group;

        var response = yield dialog.choose (this, null);

        if (response == "rename") {
            var text = entry.text;

            try {
                var library = Library.get_instance ();

                if (text == game.default_title)
                    library.rename_game (game, null);
                else
                    library.rename_game (game, text);
            } catch (Error e) {
                WidgetUtils.show_toast (this, new Adw.Toast.format (
                    _("Failed to rename game: %s"), e.message
                ));
            }
        }
    }

    private async void set_custom_cover () {
        var root = get_root () as Gtk.Window;
        var dialog = new Gtk.FileDialog ();
        File? file = null;

        dialog.title = _("Select Cover");

        var filters = new ListStore (typeof (Gtk.FileFilter));

        var filter = new Gtk.FileFilter ();
        filter.name = _("Image Files");

        var mime_types = ImageUtils.get_mime_types ();
        foreach (var mime_type in mime_types)
            filter.add_mime_type (mime_type);

        filters.append (filter);

        dialog.filters = filters;

        try {
            file = yield dialog.open (root, null);
        } catch (Gtk.DialogError e) {
            return;
        } catch (Error e) {
            WidgetUtils.show_toast (this, new Adw.Toast (e.message));
            return;
        }

        if (file == null)
            return;

        try {
            yield Library.get_instance ().override_cover (game, file);
        } catch (Error e) {
            warning ("Failed to set custom cover: %s", e.message);
            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Failed to set custom cover: %s"), e.message
            ));
        }

        update_cover_cb ();
    }

    private async void remove_custom_cover () {
        try {
            yield Library.get_instance ().remove_cover_override (game);
        } catch (Error e) {
            warning ("Failed to remove custom cover: %s", e.message);
            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Failed to remove custom cover: %s"), e.message
            ));
        }

        update_cover_cb ();
    }

    private void update_cover_cb () {
        action_set_enabled (
            "game.remove-custom-cover",
            Library.get_instance ().has_cover_override (game)
        );
    }

    private void scroll_cb () {
        if (scroll_idle_cb_id > 0)
            return;

        scroll_idle_cb_id = Idle.add_once (scroll_idle_cb);
    }

    private void scroll_idle_cb () {
        scroll_idle_cb_id = 0;

        Graphene.Rect bounds = {};
        if (!title_box.compute_bounds (scrolled_window, out bounds)) {
            title_revealer.reveal_child = false;
            return;
        }

        int single_line_height;

        title_box.measure (VERTICAL, -1, null, out single_line_height, null, null);

        float height = bounds.size.height + title_box.margin_top + title_box.margin_bottom;
        float target = bounds.origin.y + height - single_line_height / 2.0f;

        title_revealer.reveal_child = target < 0;
    }
}
