// This file is part of Highscore. License: GPL-3.0-or-later
// vala-lint=skip-file

public class Highscore.Application : Adw.Application {
    private bool games_loaded;
    private Settings settings;
    private weak MainWindow main_window;

    public Application () {
        Object (
            application_id: Config.APPLICATION_ID,
            flags: ApplicationFlags.HANDLES_OPEN | ApplicationFlags.HANDLES_COMMAND_LINE,
            version: Config.VERSION
        );
    }

    construct {
        ActionEntry[] action_entries = {
            { "open", on_open_action },
            { "about", on_about_action },
            { "preferences", on_preferences_action },
            { "help", on_help_action },
            { "quit", on_quit_action }
        };
        add_action_entries (action_entries, this);
        set_accels_for_action ("app.open",        {"<primary>o"});
        set_accels_for_action ("app.preferences", {"<primary>comma"});
        set_accels_for_action ("app.help",        {"F1"});
        set_accels_for_action ("app.quit",        {"<primary>q"});

        OptionEntry[] options = {
            { "uid",            'u',  NONE, STRING,         null, N_("Launch the game with specified uid") },
            { "search",         's',  NONE, STRING,         null, N_("Show games with the given filter") },
            { OPTION_REMAINING, 0,    NONE, FILENAME_ARRAY, null, null, N_("[FILE…]") },
            { null }
        };
        add_main_option_entries (options);
    }

    protected override void startup () {
        set_resource_base_path ("/app/drey/Highscore");

        base.startup ();

        settings = new Settings ("app.drey.Highscore");
        settings.changed["always-dark"].connect (update_color_scheme);

        update_color_scheme ();

        FeedbackdRumble.get_instance ().start.begin ();
        ImageUtils.init_glycin ();
    }

    private void update_color_scheme () {
        if (settings.get_boolean ("always-dark"))
            style_manager.color_scheme = FORCE_DARK;
        else
            style_manager.color_scheme = DEFAULT;
    }

    public override int command_line (ApplicationCommandLine command_line) {
        var options = command_line.get_options_dict ();

        if (options.contains ("uid")) {
            var uid_value = options.lookup_value ("uid", VariantType.STRING);
            var uid = uid_value.get_string ();

            string? search_terms = null;

            if (options.contains ("search")) {
                var search_value = options.lookup_value (
                    "search", VariantType.STRING
                );
                search_terms = search_value.get_string ();
           }

            hold ();
            run_by_uid.begin (uid, search_terms, () => release ());

            return 0;
        }

        if (options.contains ("search")) {
            var search_value = options.lookup_value (
                "search", VariantType.STRING
            );
            var search_terms = search_value.get_string ();

            activate ();
            main_window.run_search (search_terms);

            return 0;
        }

        if (options.contains (OPTION_REMAINING)) {
            File[] files = {};

            var remaining_value = options.lookup_value (
                OPTION_REMAINING, VariantType.BYTESTRING_ARRAY
            );
            var remaining = remaining_value.get_bytestring_array ();

            foreach (var filename in remaining)
                files += command_line.create_file_for_arg (filename);

            open (files, "");

            return 0;
        }

        activate ();

        return 0;
    }

    protected override void activate () {
        base.activate ();

        if (main_window == null) {
            var win = new MainWindow (this);
            main_window = win;
        }

        main_window.present ();

        load_games.begin (() => main_window.show_games ());
    }

    private async void load_games () {
        if (games_loaded)
            return;

        bool show_welcome = !LibraryUtils.has_library_dir ();

        if (WELCOME in Debug.get_flags ())
            show_welcome = true;

        if (show_welcome) {
            var dialog = new WelcomeDialog ();

            dialog.closed.connect (() => load_games.callback ());

            dialog.present (main_window);

            yield;
        } else {
            var library = Library.get_instance ();

            yield library.load_games ();
        }

        try {
            yield SnapshotMigrations.migrate (SnapshotUtils.get_save_dir ());
        } catch (Error e) {
            critical ("Failed to migrate snapshots: %s", e.message);
        }

        games_loaded = true;
    }

    protected override void open (File[] files, string hint) {
        hold ();
        run_files.begin (files);
        release ();
    }

    private void on_open_action () {
        open_action_do.begin ();
    }

    private async void open_action_do () {
        try {
            var files = yield open_files ();

            if (files.length == 0)
                return;

            yield run_files (files);
        } catch (Error e) {
            var window = new StandaloneWindow (this);
            window.show_error (new ErrorPage () {
                title = _("Failed to open game"),
                description = e.message,
            });
            window.present ();
        }
    }

    private async File[] open_files (Platform? platform = null) throws Error {
        var dialog = new Gtk.FileDialog ();
        ListModel? files_model = null;

        var registry = PlatformRegistry.get_instance ();

        var filters = new ListStore (typeof (Gtk.FileFilter));

        if (platform != null) {
            var filter = new Gtk.FileFilter () {
                name = platform.name,
            };

            foreach (var mime_type in platform.mime_types)
                filter.add_mime_type (mime_type);

            filters.append (filter);
        } else {
            var all_filter = new Gtk.FileFilter ();
            all_filter.name = _("All Games");

            foreach (var mime_type in registry.list_mime_types ())
                all_filter.add_mime_type (mime_type);

            filters.append (all_filter);

            var platforms = registry.get_all_platforms ();
            foreach (var p in platforms) {
                var filter = new Gtk.FileFilter () {
                    name = p.name,
                };

                foreach (var mime_type in p.mime_types)
                    filter.add_mime_type (mime_type);

                filters.append (filter);
            }
        }

        dialog.filters = filters;

        dialog.title = _("Open Game");

        try {
            files_model = yield dialog.open_multiple (active_window, null);
        } catch (Gtk.DialogError e) {
            return {};
        }

        if (files_model == null)
            return {};

        File[] files = {};

        for (uint i = 0; i < files_model.get_n_items (); i++)
            files += files_model.get_item (i) as File;

        return files;
    }

    public RunnerWindow? get_window_for_game (Game game) {
        foreach (var window in get_windows ()) {
            if (!(window is RunnerWindow))
                continue;

            var runner_window = window as RunnerWindow;
            var runner = runner_window.runner;

            if (runner == null)
                continue;

            var running_game = runner.game;

            if (running_game == null)
                continue;

            if (running_game.uid == game.uid)
                return runner_window;
        }

        return null;
    }

    public bool try_focus_existing_window (Game game) {
        var window = get_window_for_game (game);

        if (window == null)
            return false;

        window.present ();
        return true;
    }

    private async void run_files_error_clicked (GameLoader loader, StandaloneWindow window) {
        try {
            var new_files = yield open_files (loader.get_platform ());

            loader.add_files (new_files);
        } catch (Error e) {
            window.show_error (new ErrorPage () {
                title = _("Failed to open game"),
                description = e.message,
            });
        }
    }

    private async void run_files (owned File[] files) {
        Game? game = null;

        hold ();

        var window = new StandaloneWindow (this);
        window.present ();

        if (likely (LibraryUtils.has_library_dir ()))
            yield load_games ();

        var loader = new GameLoader ();
        loader.add_files (files);

        do {
            window.reset ();

            Error? error = null;

            try {
                game = yield loader.try_load ();
            } catch (Error e) {
                error = e;
            }

            if (!window.visible) {
                release ();
                return;
            }

            if (unlikely (error != null)) {
                try {
                    throw error;
                } catch (GameLoaderError.MISSING_MEDIA e) {
                    var page = new ErrorPage () {
                        icon_name = "media-optical-symbolic",
                        title = _("Missing Media"),
                        description = e.message,
                        has_button = true,
                        button_label = _("Add Files"),
                        drop_enabled = true,
                        drop_title = _("Drop Media to Open"),
                        drop_icon_name = "document-open-symbolic",
                    };

                    page.button_clicked.connect (() => {
                        run_files_error_clicked.begin (loader, window, () => {
                            run_files.callback ();
                        });
                    });

                    page.drop.connect (list => {
                        File[] new_files = {};

                        foreach (var file in list.get_files ())
                            new_files += file;

                        bool ret = loader.add_files (new_files);
                        run_files.callback ();

                        return ret;
                    });

                    window.show_error (page);

                    ulong close_request_cb_id = window.close_request.connect (() => {
                        window = null;
                        run_files.callback ();
                        return Gdk.EVENT_PROPAGATE;
                    });

                    yield;

                    if (window == null) {
                        release ();
                        return;
                    } else {
                        window.disconnect (close_request_cb_id);
                    }
                } catch (Error e) {
                    window.show_error (new ErrorPage () {
                        title = _("Unable to run the game"),
                        description = e.message,
                    });

                    release ();
                    return;
                }
            }
        } while (game == null);

        var library_game = Library.get_instance ().find_game_by_uid (game.uid);
        if (library_game != null)
            game = library_game;

        if (try_focus_existing_window (game)) {
            window.close ();
            release ();
            return;
        }

        yield window.run_game (game);
        release ();
    }

    public async void run_game_standalone (Game game) {
        if (try_focus_existing_window (game))
            return;

        var window = new StandaloneWindow (this);

        yield window.run_game (game);
        window.present ();
    }

    private async void run_by_uid (string uid, string? search_terms) {
        yield load_games ();

        var game = Library.get_instance ().find_game_by_uid (uid);

        if (unlikely (game == null)) {
            print ("No game found with uid: %s\n", uid);
            return;
        }

        if (try_focus_existing_window (game))
            return;

        if (main_window == null) {
            var win = new MainWindow (this);
            main_window = win;

            main_window.show_games ();
        }

        if (main_window != null && main_window.runner == null) {
            if (search_terms != null)
                main_window.run_search (search_terms);

            yield main_window.run_game (game, null);
            main_window.present ();

            return;
        }

        yield run_game_standalone (game);
    }

    private void on_about_action () {
        var appdata = "/app/drey/Highscore/app.drey.Highscore.metainfo.xml";
        string[] developers = {
            _("Alice Mikhaylenko https://nyaa.place/"),
            _("Victoria Lacroix https://www.vtrlx.ca/about/")
        };

        var about = new Adw.AboutDialog.from_appdata (appdata, null) {
            version = @"$(Config.VERSION)$(Config.VERSION_SUFFIX)",
            developers = developers,
            copyright = "© 2023-2026 Alice Mikhaylenko",
            translator_credits = _("translator-credits"),
            debug_info = DebugInfo.get_debug_info (),
            debug_info_filename = "highscore-debug-info.txt",
        };

        about.add_legal_section (
            _("Trademark Disclaimer"), null, CUSTOM,
            _("All trademarks, service marks, trade names, trade dress, product names and logos are property of their respective owners. All company, product and service names used in this product are for identification purposes only. Use of these names, logos, and brands does not imply endorsement.")
        );

        about.add_link (_("_Chat"), "https://matrix.to/#/#highscore:gnome.org");

        var filters = VideoFilterRegistry.get_instance ().get_unique_internal_filters ();

        foreach (var filter in filters) {
            var title = _("%s Shader").printf (filter.internal_name ?? filter.display_name);
            var authors = filter.authors;
            var copyright = filter.copyright;
            var license = filter.license;
            var license_text = filter.license_text;

            if (authors != null)
                about.add_credit_section (title, authors);

            if (authors != null || copyright != null || license != UNKNOWN || license_text != null) {
                string? copyright_str = null;

                if (copyright != null)
                    copyright_str = string.joinv ("\n", copyright);
                else if (authors != null && license_text == null)
                    copyright_str = _("By %s").printf (string.joinv (", ", authors));

                about.add_legal_section (title, copyright_str, license, license_text);
            }
        }

        about.add_credit_section (_("LCD Color Correction Shaders"), { "Pokefan531" });

        about.present (active_window);
    }

    private void on_preferences_action () {
        new PreferencesDialog ().present (active_window);
    }

    public async void show_help (string page) {
        if (unlikely (active_window == null))
            return;

        var uri = @"help:$(Config.APPLICATION_ID)/$page";

        var context = active_window.get_display ().get_app_launch_context ();

        try {
            yield AppInfo.launch_default_for_uri_async (uri, context);
        } catch (Error e) {
             warning ("Failed to show help: %s", e.message);
        }
    }

    private void on_help_action () {
        show_help.begin ("index");
    }

    private void on_quit_action () {
        if (WidgetUtils.get_visible_dialog (active_window) != null)
            return;

        var windows = get_windows ().copy ();

        foreach (var w in windows) {
            while (true) {
                var dialog = WidgetUtils.get_visible_dialog (w);

                if (dialog == null)
                    break;

                if (!dialog.close ())
                    return;
            }

            w.close ();
        }
    }
}
