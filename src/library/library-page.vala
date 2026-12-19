// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.LibraryViewType {
    ALL,
    RECENT,
    STARRED,
    PLATFORM
}

private class Highscore.LibrarySidebarItem : Adw.SidebarItem {
    public LibraryViewType view_type { get; construct; }
    public Platform? platform { get; construct; }

    private FirmwareList[] firmware_lists;

    private Gtk.Button firmware_button;

    public LibrarySidebarItem (LibraryViewType view_type, Platform? platform) {
        Object (view_type: view_type, platform: platform);
    }

    construct {
        switch (view_type) {
            case ALL:
                title = _("All Games");
                icon_name = "all-games-symbolic";
                break;
            case RECENT:
                title = _("Recently Played");
                icon_name = "recent-games-symbolic";
                break;
            case STARRED:
                title = _("Starred");
                icon_name = "starred-games-symbolic";
                break;
            case PLATFORM:
                assert (platform != null);
                title = platform.name;
                icon_name = platform.icon_name;
                break;
            default:
                assert_not_reached ();
        }

        if (platform != null) {
            firmware_lists = {};

            var manager = FirmwareManager.get_instance ();
            var platform_list = manager.list_firmware_for_platform (platform);

            if (platform_list != null)
                firmware_lists += platform_list;

            foreach (var adapter in platform.get_adapter_platforms ()) {
                var adapter_list = manager.list_firmware_for_platform (adapter);
                if (adapter_list != null)
                    firmware_lists += adapter_list;
            }

            if (firmware_lists.length > 0) {
                firmware_button = new Gtk.Button.from_icon_name ("dialog-warning-symbolic") {
                    visible = false,
                    valign = CENTER,
                    tooltip_text = _("Firmware Missing"),
                    action_name = "library.open-firmware-preferences",
                };
                firmware_button.add_css_class ("sidebar-button");

                suffix = firmware_button;

                update_firmware_icon ();

                foreach (var list in firmware_lists)
                    list.changed.connect (update_firmware_icon);
            }
        }
    }

    ~LibrarySidebarItem () {
        if (firmware_lists != null) {
            foreach (var list in firmware_lists)
                list.changed.disconnect (update_firmware_icon);
        }
    }

    private void update_firmware_icon () {
        if (platform == null)
            return;

        var core_registry = CoreRegistry.get_instance ();
        var platform_registry = PlatformRegistry.get_instance ();

        try {
            foreach (var list in firmware_lists) {
                // Skip adapters
                var platform_obj = platform_registry.get_platform (list.platform);
                if (platform_obj.is_adapter)
                    continue;

                var core = core_registry.get_core_for_platform (platform);

                foreach (var f in list.list_firmware ()) {
                    if (UNIMPORTANT in f.flags)
                        continue;

                    if (core == null || core.get_firmware_requirement (list.platform, f.id) != REQUIRED)
                        continue;

                    f.check ();
                }
            }

            firmware_button.visible = false;
            firmware_button.tooltip_text = null;
        } catch (Error e) {
            firmware_button.visible = true;
            firmware_button.tooltip_text = e.message;
        }
    }
}

[GtkTemplate (ui = "/app/drey/Highscore/library/library-page.ui")]
public class Highscore.LibraryPage : Adw.NavigationPage {
    public signal void game_activated (Game game, Gtk.Widget? thumbnail);

    [GtkChild]
    private unowned Gtk.Stack loading_stack;
    [GtkChild]
    private unowned Gtk.ProgressBar progress;
    [GtkChild]
    private unowned Gtk.Label progress_label;
    [GtkChild]
    private unowned Adw.OverlaySplitView split_view;
    [GtkChild]
    private unowned Adw.Sidebar sidebar;
    [GtkChild]
    private unowned Adw.SidebarSection main_section;
    [GtkChild]
    private unowned Adw.SidebarSection platforms_section;
    [GtkChild]
    private unowned Adw.WindowTitle content_title;
    [GtkChild]
    private unowned Gtk.SearchBar search_bar;
    [GtkChild]
    private unowned Gtk.SearchEntry search_entry;
    [GtkChild]
    private unowned Gtk.Stack content_stack;
    [GtkChild]
    private unowned Adw.StatusPage empty_page;
    [GtkChild]
    private unowned Gtk.Box empty_page_child;
    [GtkChild]
    private unowned Gtk.Label rom_hint;
    [GtkChild]
    private unowned Gtk.GridView grid_view;
    [GtkChild]
    private unowned GamepadHintBar gamepad_hint_bar;

    public LibraryViewType current_view_type { get; private set; }
    public Platform? current_platform { get; private set; }

    private Settings settings;

    private LibrarySidebarItem all_games_item;
    private LibrarySidebarItem recent_item;
    private LibrarySidebarItem starred_item;

    private Gtk.StringFilter search_filter;
    private Gtk.CustomFilter view_filter;
    private Gtk.CustomSorter game_sorter;
    private Gtk.SingleSelection selection;

    private Game? last_game;

    public bool compact { get; set; }
    public bool search_mode { get; set; }

    public bool show_empty_platforms { get; set; }

    private ListModel model;

    private ulong model_items_changed_id;
    private ulong model_notify_empty_id;

    private bool focusing_sidebar;

    private Cancellable? rescan_cancellable;
    private Adw.Toast? undo_toast;

    construct {
        settings = new Settings ("app.drey.Highscore");

        settings.bind ("show-empty-platforms", this, "show-empty-platforms", GET);

        var controller = new GamepadController (this);
        gamepad_hint_bar.controller = controller;

        controller.navigate.connect (gamepad_navigate_cb);
        controller.select.connect (gamepad_select_cb);
        controller.cancel.connect (gamepad_cancel_cb);

        Adw.bind_property_to_css_class (
            this, "compact", grid_view, "compact", SYNC_CREATE
        );

        search_bar.connect_entry (search_entry);

        var expr = new Gtk.PropertyExpression (typeof (Game), null, "title");
        search_filter = new Gtk.StringFilter (expr);
        view_filter = new Gtk.CustomFilter (filter_cb);
        game_sorter = new Gtk.CustomSorter (sorter_cb);

        all_games_item = new LibrarySidebarItem (ALL, null);
        main_section.append (all_games_item);

        recent_item = new LibrarySidebarItem (RECENT, null);
        main_section.append (recent_item);

        starred_item = new LibrarySidebarItem (STARRED, null);
        main_section.append (starred_item);

        var platforms = PlatformRegistry.get_instance ().get_all_platforms ();

        foreach (var platform in platforms) {
            var item = new LibrarySidebarItem (PLATFORM, platform);

            platforms_section.append (item);
        }

        var library = Library.get_instance ();
        library.game_added.connect (game_added_cb);
        library.game_renamed.connect (game_renamed_cb);
        library.game_removed.connect (game_removed_cb);
        library.recent_added.connect (recent_added_cb);
        library.recent_changed.connect (recent_changed_cb);
        library.recent_removed.connect (recent_removed_cb);
        library.game_starred.connect (game_starred_cb);
        library.game_unstarred.connect (game_unstarred_cb);
        library.deferred_error.connect (deferred_error_cb);

        set_focusing_sidebar (false);

        notify["show-empty-platforms"].connect (update_visibility);

        update_visibility ();

        sidebar.selected = all_games_item.get_index ();
        show_platform (all_games_item);
    }

    private void gamepad_navigate_cb (InputDirection dir) {
        bool is_rtl = get_direction () == RTL;

        if (is_rtl && (dir == LEFT || dir == RIGHT))
            dir = dir.opposite ();

        if (focusing_sidebar) {
            // We're in sidebar, handle that
            var selected_item = sidebar.get_selected_item ();

            if (selected_item == null)
                return;

            int selected = (int) selected_item.get_index ();

            switch (dir) {
                case UP:
                    while (true) {
                        selected--;

                        var new_item = sidebar.get_item (selected);
                        if (new_item == null || (new_item.visible && new_item.enabled))
                            break;
                    }
                    break;
                case DOWN:
                    while (true) {
                        selected++;

                        var new_item = sidebar.get_item (selected);
                        if (new_item == null || (new_item.visible && new_item.enabled))
                            break;
                    }
                    break;
                case LEFT:
                    get_display ().beep ();
                    break;
                case RIGHT:
                    focus_grid ();
                    break;
                default:
                    assert_not_reached ();
            }

            var new_item = sidebar.get_item (selected);

            if (new_item != null) {
                sidebar.selected = new_item.get_index ();
                sidebar.grab_focus ();
                show_platform (new_item as LibrarySidebarItem);
            } else {
                get_display ().beep ();
            }

            return;
        }

        var focus_dir = dir.get_focus_direction ();

        if (!grid_view.child_focus (focus_dir)) {
            get_display ().beep ();
            return;
        }

        var list_item = grid_view.get_focus_child ();
        if (list_item == null)
            return;

        var child = list_item.get_first_child ();
        assert (child != null);

        // Let's keep this a bit generic in case we use a listview/gridview
        // elsewhere, will just have to remember to have a :position property
        // on all of them
        uint position;
        child.get ("position", out position, null);

        grid_view.scroll_to (position, SELECT, null);
    }

    private void gamepad_select_cb () {
        if (focusing_sidebar) {
            focus_grid ();
            return;
        }

        uint selected = selection.selected;
        if (selected == Gtk.INVALID_LIST_POSITION)
            return;

        grid_view.activate (selected);
    }

    private void gamepad_cancel_cb () {
        if (focusing_sidebar)
            return;

        set_focusing_sidebar (true);

        sidebar.grab_focus ();

        if (split_view.collapsed)
            split_view.show_sidebar = true;
    }

    private bool filter_cb (Object item) {
        var game = item as Game;

        bool trashing = game.deferred_action == MOVE_TO_TRASH;

        switch (current_view_type) {
            case ALL:
                return !trashing;
            case RECENT:
                return !trashing && game.last_played != null &&
                       game.deferred_action != REMOVE_FROM_RECENT;
            case STARRED:
                return !trashing && game.starred;
            case PLATFORM:
                return !trashing && game.platform == current_platform;
            default:
                assert_not_reached ();
        }
    }

    private int sorter_cb (void* a, void* b) {
        var game_a = a as Game;
        var game_b = b as Game;

        if (current_view_type == RECENT) {
            int ret = Game.compare_recent (game_a, game_b);
            if (ret != 0)
                return ret;
        }

        return Game.compare (game_a, game_b);
    }

    private void game_added_cb () {
        view_filter.changed (LESS_STRICT);
    }

    private void game_renamed_cb () {
        view_filter.changed (DIFFERENT);
    }

    private void game_removed_cb () {
        view_filter.changed (MORE_STRICT);
    }

    private void recent_added_cb () {
        if (current_view_type == RECENT)
            game_sorter.changed (LESS_STRICT);
    }

    private void recent_changed_cb () {
        if (current_view_type == RECENT)
            game_sorter.changed (DIFFERENT);
    }

    private void recent_removed_cb () {
        if (current_view_type == RECENT)
            view_filter.changed (MORE_STRICT);
    }

    private void game_starred_cb () {
        if (current_view_type == STARRED)
            view_filter.changed (LESS_STRICT);
    }

    private void game_unstarred_cb () {
        if (current_view_type == STARRED)
            view_filter.changed (MORE_STRICT);
    }

    private void deferred_error_cb (string message, Error error) {
        critical (message);
        WidgetUtils.show_toast (this, new Adw.Toast (message));
    }

    static construct {
        install_action (
            "library.open-folder", null,
            (Gtk.WidgetActionActivateFunc) open_library_folder_cb
        );

        install_action (
            "library.rescan", null,
            (Gtk.WidgetActionActivateFunc) rescan_cb
        );

        install_action (
            "library.cancel-rescan", null,
            (Gtk.WidgetActionActivateFunc) cancel_rescan
        );

        install_action (
            "library.open-firmware-preferences", null,
            (Gtk.WidgetActionActivateFunc) firmware_preferences_cb
        );

        install_property_action ("library.search", "search-mode");

        add_binding_action (
            Gdk.Key.F, Gdk.ModifierType.CONTROL_MASK, "library.search", null
        );

        typeof (FadeInSpinner).ensure ();
        typeof (LibraryGridItem).ensure ();
    }

    private void open_library_folder_cb () {
        open_library_folder.begin ();
    }

    private void rescan_cb () {
        rescan.begin ();
    }

    private void firmware_preferences_cb () {
        var dialog = new PreferencesDialog ();
        dialog.show_page ("firmware");
        dialog.present (this);
    }

    protected override void map () {
        base.map ();

//        search_bar.key_capture_widget = get_root () as Gtk.Widget;
// TODO something in gtk is broken and it causes compose key to work even in game
    }

    protected override void unmap () {
//        search_bar.key_capture_widget = null;

        base.unmap ();
    }

    protected override void shown () {
        if (!get_mapped ())
            return;

        var focus = get_root ().get_focus ();

        if (focus != null) {
            if (last_game != null && selection.selected == Gtk.INVALID_LIST_POSITION) {
                uint n = selection.get_n_items ();

                for (uint i = 0; i < n; i++) {
                    var game = selection.get_item (i) as Game;

                    if (game == last_game) {
                        selection.selected = i;
                        break;
                    }
                }

                last_game = null;
            }

            focus_grid ();
        }
    }

    [GtkCallback]
    private void grid_activate_cb (uint position) {
        var model = grid_view.model;

        var game = model.get_item (position) as Game;

        var list_item = grid_view.get_focus_child ();
        if (list_item == null)
            list_item = grid_view.get_first_child ();

        if (list_item == null) {
            activate_game (game, null);
            return;
        }

        var child = list_item.get_first_child ();
        assert (child != null);

        var item = child as LibraryGridItem;

        activate_game (game, item.get_cover ());
    }

    private async void open_library_folder () {
        var settings = new Settings ("app.drey.Highscore");

        var library_path = settings.get_string ("library-dir");
        var library_file = File.new_for_path (library_path);

        var root = get_root ();
        if (unlikely (root == null))
            return;

        var window = root as Gtk.Window;

        var launcher = new Gtk.FileLauncher (library_file);

        try {
            yield launcher.launch (window, null);
        } catch (Error e) {
            if (e.matches (Gtk.DialogError.quark (), Gtk.DialogError.CANCELLED) ||
                e.matches (Gtk.DialogError.quark (), Gtk.DialogError.DISMISSED)) {
                return;
            }

            critical ("Failed to show in Files: %s", e.message);

            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Failed to show in Files: %s"), e.message
            ));
        }
    }

    private void update_scan_progress (uint n_games, double scan_progress) {
        if (rescan_cancellable == null || rescan_cancellable.is_cancelled ())
            return;

        progress_label.label = ngettext (
            "Found %u game",
            "Found %u games",
            n_games
        ).printf (n_games);

        progress.fraction = scan_progress;
    }

    private async void rescan () {
        rescan_cancellable = new Cancellable ();

        var library = Library.get_instance ();

        progress_label.visible = true;
        update_scan_progress (0, 0);

        yield WidgetUtils.change_stack_child_by_name (loading_stack, "scanning");

        if (rescan_cancellable.is_cancelled ()) {
            loading_stack.visible_child_name = "content";
            rescan_cancellable = null;
            return;
        }

        if (model_items_changed_id > 0) {
            model.disconnect (model_items_changed_id);
            model_items_changed_id = 0;
        }
        if (model_notify_empty_id > 0) {
            model.disconnect (model_notify_empty_id);
            model_notify_empty_id = 0;
        }

        grid_view.model = null;
        model = null;

        yield library.rescan (update_scan_progress, rescan_cancellable);

        show_games ();

        rescan_cancellable = null;
    }

    private void cancel_rescan () {
        if (rescan_cancellable == null)
            return;

        rescan_cancellable.cancel ();

        progress_label.label = _("Cancelling…");
    }

    public void show_games () {
        if (grid_view.model != null)
            return;

        model = Library.get_instance ().get_games ();
        var sort_model = new Gtk.SortListModel (model, game_sorter);
        var multi_filter = new Gtk.EveryFilter ();
        multi_filter.append (view_filter);
        multi_filter.append (search_filter);
        var filter_model = new Gtk.FilterListModel (sort_model, multi_filter);
        selection = new Gtk.SingleSelection (filter_model) {
            autoselect = false,
            can_unselect = true,
        };

        selection.selected = Gtk.INVALID_LIST_POSITION;

        update_visibility ();

        model_items_changed_id = model.items_changed.connect (items_changed_cb);

        search_filter.changed.connect (items_changed_cb);

        grid_view.model = selection;

        loading_stack.visible_child_name = "content";

        filter_model.notify["n-items"].connect (update_empty_stack);

        update_empty_stack ();

        if (gamepad_hint_bar.controller.main_gamepad != null)
            focus_grid ();
    }

    private void items_changed_cb () {
        update_visibility ();
        update_empty_stack ();
    }

    private string get_platform_hint (Platform platform) {
        string[] bold_extensions = {};

        foreach (var ext in platform.extensions)
            bold_extensions += @"<b>$ext</b>";

        return _("Game file extensions: %s").printf (
            string.joinv (", ", bold_extensions)
        );
    }

    private void show_platform (LibrarySidebarItem? item) {
        var last_view_type = current_view_type;

        if (item != null)
            current_view_type = item.view_type;
        else
            current_view_type = ALL;

        switch (current_view_type) {
            case ALL:
                current_platform = null;
                content_title.title = _("All Games");
                empty_page.icon_name = "all-games-symbolic";
                empty_page.title = _("No Games Found");
                empty_page.description = _("Add some games to your library");
                empty_page_child.visible = true;
                rom_hint.label = "";
                rom_hint.visible = false;
                break;
            case RECENT:
                current_platform = null;
                content_title.title = _("Recently Played");
                empty_page.icon_name = "recent-games-symbolic";
                empty_page.title = _("No Recent Games");
                empty_page.description = _("Games will appear here if you play them");
                empty_page_child.visible = false;
                rom_hint.label = "";
                rom_hint.visible = false;
                break;
            case STARRED:
                current_platform = null;
                content_title.title = _("Starred");
                empty_page.icon_name = "starred-games-symbolic";
                empty_page.title = _("No Starred Games");
                empty_page.description = _("Starred games will appear here");
                empty_page_child.visible = false;
                rom_hint.label = "";
                rom_hint.visible = false;
                break;
            case PLATFORM:
                current_platform = item.platform;
                content_title.title = item.platform.name;
                empty_page.icon_name = current_platform.icon_name;
                empty_page.title = _("No Games Found");
                empty_page.description = _("Add some games to your library");
                empty_page_child.visible = true;
                rom_hint.label = get_platform_hint (current_platform);
                rom_hint.visible = true;
                break;
            default:
                assert_not_reached ();
        }

        view_filter.changed (DIFFERENT);

        if ((current_view_type == RECENT) != (last_view_type == RECENT))
            game_sorter.changed (DIFFERENT);

        if (selection != null && selection.n_items > 0)
            grid_view.scroll_to (0, SELECT, null);

        WidgetUtils.toggle_css_class (this, "starred", current_view_type == STARRED);
    }

    [GtkCallback]
    private void sidebar_activated_cb (uint index) {
        var item = sidebar.get_item (index) as LibrarySidebarItem;

        show_platform (item);

        if (split_view.collapsed)
            split_view.show_sidebar = false;
    }

    [GtkCallback]
    private void search_changed_cb () {
        search_filter.search = search_entry.text;
    }

    [GtkCallback]
    private void search_activated_cb () {
        if (search_entry.text == null || search_entry.text == "")
            return;

        if (selection.get_n_items () == 0)
            return;

        selection.set_selected (0);
        grid_view.grab_focus ();
        grid_activate_cb (0);
    }

    private void update_visibility () {
        if (model == null)
            return;

        var visible_platforms = new GenericSet<Platform> (Platform.hash, Platform.equal);
        var enabled_platforms = new GenericSet<Platform> (Platform.hash, Platform.equal);
        bool has_recent = false;
        bool has_starred = false;

        bool search_enabled = search_filter.search != null && search_filter.search != "";

        if (search_enabled || !show_empty_platforms) {
            var n_games = model.get_n_items ();
            for (uint i = 0; i < n_games; i++) {
                var game = model.get_item (i) as Game;

                if (!show_empty_platforms && !(game.platform in visible_platforms))
                    visible_platforms.add (game.platform);

                if (search_enabled) {
                    if (game.platform in enabled_platforms && has_recent && has_starred)
                        continue;

                    if (!search_filter.match (game))
                        continue;

                    enabled_platforms.add (game.platform);

                    if (game.last_played != null)
                        has_recent = true;

                    if (game.starred)
                        has_starred = true;
                }
            }
        }

        for (uint i = 0; true; i++) {
            var item = platforms_section.get_item (i);
            if (item == null)
                break;

            var sidebar_item = item as LibrarySidebarItem;

            item.visible = show_empty_platforms || sidebar_item.platform in visible_platforms;
            item.enabled = !search_enabled || sidebar_item.platform in enabled_platforms;
        }

        all_games_item.enabled = !search_enabled || enabled_platforms.length > 0;
        recent_item.enabled = !search_enabled || has_recent;
        starred_item.enabled = !search_enabled || has_starred;

        var selected = sidebar.get_selected_item ();

        if (selected == null || !selected.enabled || !selected.visible) {
            if (all_games_item.enabled) {
                sidebar.selected = all_games_item.get_index ();
                show_platform (all_games_item);
            } else {
                sidebar.selected = Gtk.INVALID_LIST_POSITION;
                show_platform (null);
            }
        }
    }

    private void update_empty_stack () {
        var selection = grid_view.model as Gtk.SingleSelection;
        var model = selection.model;

        bool search_enabled = search_filter.search != null && search_filter.search != "";

        if (model.get_n_items () > 0)
            content_stack.visible_child_name = "content";
        else if (search_enabled)
            content_stack.visible_child_name = "empty-search";
        else
            content_stack.visible_child_name = "empty";

        update_gamepad_hints ();
    }

    private void update_gamepad_hints () {
        if (focusing_sidebar) {
            gamepad_hint_bar.controller.select_label = _("Select");
            gamepad_hint_bar.controller.cancel_label = "";
        } else if (content_stack.visible_child_name != "content") {
            gamepad_hint_bar.controller.select_label = "";
            gamepad_hint_bar.controller.cancel_label = _("Back");
        } else {
            gamepad_hint_bar.controller.select_label = _("Run");
            gamepad_hint_bar.controller.cancel_label = _("Back");
        }
    }

    private void set_focusing_sidebar (bool sidebar) {
        focusing_sidebar = sidebar;

        WidgetUtils.toggle_css_class (this, "focusing-sidebar", focusing_sidebar);

        split_view.pin_sidebar = focusing_sidebar;

        update_gamepad_hints ();
    }

    private void focus_grid () {
        set_focusing_sidebar (false);

        grid_view.grab_focus ();

        uint selected = selection.selected;

        if (selected == Gtk.INVALID_LIST_POSITION && selection.n_items > 0)
            grid_view.scroll_to (0, SELECT, null);

        if (split_view.collapsed)
            split_view.show_sidebar = false;
    }

    public void run_search (string terms) {
        search_entry.text = terms;
        search_entry.set_position (-1);
        search_bar.search_mode_enabled = true;
    }

    private void undo_cb () {
        Library.get_instance ().undo ();

        undo_toast = null;
    }

    private void undo_dismissed_cb () {
        Library.get_instance ().commit.begin ();

        undo_toast = null;
    }

    private async void start_deferred_action (
        Game game,
        uint position,
        Library.DeferredAction action
    ) {
        var library = Library.get_instance ();
        uint n_items = selection.get_n_items ();

        if (n_items > 1 && position == n_items - 1)
            position--;

        switch (action) {
            case REMOVE_FROM_RECENT:
                yield library.remove_from_recent (game);
                break;
            case MOVE_TO_TRASH:
                yield library.move_to_trash (game);
                break;
            case UNSTAR:
                yield library.unstar_game_deferred (game);
                break;
            default:
                assert_not_reached ();
        }

        if (n_items > 1)
            grid_view.scroll_to (position, FOCUS, null);

        if (undo_toast == null) {
            var title = Markup.escape_text (game.title);
            string str;

            switch (action) {
                case REMOVE_FROM_RECENT:
                    str = _("‘%s’ removed from recent").printf (title);
                    break;
                case MOVE_TO_TRASH:
                    str = _("‘%s’ moved to trash").printf (title);
                    break;
                case UNSTAR:
                    str = _("‘%s’ unstarred").printf (title);
                    break;
                default:
                    assert_not_reached ();
            }

            undo_toast = new Adw.Toast (str) {
                priority = HIGH,
                button_label = _("_Undo"),
            };

            undo_toast.button_clicked.connect (undo_cb);
            undo_toast.dismissed.connect (undo_dismissed_cb);

            WidgetUtils.show_toast (this, undo_toast);
        } else {
            switch (action) {
                case REMOVE_FROM_RECENT:
                    undo_toast.title = ngettext (
                        "<span font_features='tnum=1'>%d</span> game removed from recent",
                        "<span font_features='tnum=1'>%d</span> games removed from recent",
                        library.n_deferred_games
                    ).printf (library.n_deferred_games);
                    break;
                case MOVE_TO_TRASH:
                    undo_toast.title = ngettext (
                        "<span font_features='tnum=1'>%d</span> game moved to trash",
                        "<span font_features='tnum=1'>%d</span> games moved to trash",
                        library.n_deferred_games
                    ).printf (library.n_deferred_games);
                    break;
                case UNSTAR:
                    undo_toast.title = ngettext (
                        "<span font_features='tnum=1'>%d</span> game unstarred",
                        "<span font_features='tnum=1'>%d</span> games unstarred",
                        library.n_deferred_games
                    ).printf (library.n_deferred_games);
                    break;
                default:
                    assert_not_reached ();
            }

            WidgetUtils.show_toast (this, undo_toast);
        }
    }

    public async void remove_from_recent (Game game, uint position) {
        yield start_deferred_action (game, position, REMOVE_FROM_RECENT);
    }

    public async void star_game (Game game, uint position) {
        try {
            var library = Library.get_instance ();
            yield library.star_game (game);
        } catch (Error e) {
            critical (e.message);
            WidgetUtils.show_toast (this, new Adw.Toast (e.message));
        }
    }

    public async void unstar_game (Game game, uint position) {
        if (current_view_type == STARRED) {
            yield start_deferred_action (game, position, UNSTAR);
            return;
        }

        try {
            var library = Library.get_instance ();
            yield library.unstar_game (game);
        } catch (Error e) {
            critical (e.message);
            WidgetUtils.show_toast (this, new Adw.Toast (e.message));
        }
    }

    public async void move_to_trash (Game game, uint position) {
        var app = GLib.Application.get_default () as Application;
        var window = app.get_window_for_game (game);
        if (window != null)
            return;

        bool can_trash;

        try {
            can_trash = yield Library.get_instance ().can_trash (game);
        } catch (Error e) {
            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Failed to move to trash: %s"), e.message
            ));
            return;
        }

        if (!can_trash) {
            yield delete_game (game, position);
            return;
        }

        yield start_deferred_action (game, position, MOVE_TO_TRASH);
    }

    private async void delete_game (Game game, uint position) {
        var dialog = new Adw.AlertDialog (
            _("Delete ‘%s’?").printf (game.title),
            _("This game cannot be moved to trash. Permanently delete it instead?")
        );

        dialog.add_response ("cancel", _("_Cancel"));
        dialog.add_response ("delete", _("_Delete"));

        dialog.set_response_appearance ("delete", DESTRUCTIVE);
        dialog.default_response = "delete";

        var response = yield dialog.choose (this, null);

        if (response == "delete") {
            var library = Library.get_instance ();
            uint n_items = selection.get_n_items ();

            if (n_items > 1 && position == n_items - 1)
                position--;

            try {
                yield library.delete_game (game);
            } catch (Error e) {
                WidgetUtils.show_toast (this, new Adw.Toast.format (
                    "Failed to delete '%s': %s",
                    Markup.escape_text (game.title),
                    e.message
                ));

                return;
            }

            if (n_items > 1)
                grid_view.scroll_to (position, FOCUS, null);
        }
    }

    public void activate_game (Game game, Gtk.Widget? thumbnail) {
        last_game = game;

        game_activated (game, thumbnail);
    }
}
