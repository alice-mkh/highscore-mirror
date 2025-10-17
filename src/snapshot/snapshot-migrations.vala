// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.SnapshotMigrations {
    private const int VERSION = 3;

    private async int read_version (File save_dir) throws Error {
        if (!save_dir.query_exists ())
            return VERSION;

        var version_file = save_dir.get_child (".version");
        if (!version_file.query_exists ())
            return 0;

        uint8[] contents;
        yield version_file.load_contents_async (null, out contents, null);

        var str = (string) contents;
        str = str.strip ();

        return int.parse (str);
    }

    private async void write_version (File save_dir) throws Error {
        if (!save_dir.query_exists ())
            save_dir.make_directory_with_parents ();

        var version_file = save_dir.get_child (".version");
        var version_str = @"$VERSION\n";

        yield version_file.replace_contents_async (
            version_str.data, null, false, NONE, null, null
        );
    }

    public async void migrate (File save_dir) throws Error {
        int version = yield read_version (save_dir);
        if (version >= VERSION)
            return;

        message ("Updating snapshots from version %d to %d", version, VERSION);

        if (version < 2)
            yield migrate_color_snapshots (save_dir);

        if (version < 3)
            yield migrate_mega_cd_32x_snapshots (save_dir);

        yield write_version (save_dir);
    }

    private async void migrate_color_snapshots (File save_dir) throws Error {
        var library_games = Library.get_instance ().model;
        Game[] games = {};

        uint n = library_games.get_n_items ();
        for (uint i = 0; i < n; i++) {
            var game = library_games.get_item (i) as Game;

            if (game.platform.platform == GAME_BOY_COLOR ||
                game.platform.platform == NEO_GEO_POCKET_COLOR ||
                game.platform.platform == WONDERSWAN_COLOR) {
                games += game;
            }
        }

        var register = PlatformRegister.get_instance ();

        foreach (var game in games) {
            Platform old_platform;

            if (game.platform.platform == GAME_BOY_COLOR)
                old_platform = register.get_platform (GAME_BOY);
            else if (game.platform.platform == NEO_GEO_POCKET_COLOR)
                old_platform = register.get_platform (NEO_GEO_POCKET);
            else if (game.platform.platform == WONDERSWAN_COLOR)
                old_platform = register.get_platform (WONDERSWAN);
            else
                assert_not_reached ();

            var uid_base = game.uid.substring (game.platform.id.length, -1);
            var old_uid = @"$(old_platform.id)$uid_base";

            var old_dir = save_dir.get_child (old_uid);
            var new_dir = save_dir.get_child (game.uid);

            if (!old_dir.query_exists () || new_dir.query_exists ())
                continue;

            yield FileUtils.copy_recursively (old_dir, new_dir);

            try {
                // We also have to change platform in all of the metadata
                var enumerator = yield new_dir.enumerate_children_async (
                    FileAttribute.STANDARD_NAME, FileQueryInfoFlags.NONE
                );

                for (var info = enumerator.next_file (); info != null; info = enumerator.next_file ()) {
                    var name = info.get_name ();
                    var child = new_dir.get_child (name);
                    var metadata = child.get_child ("metadata");

                    if (!metadata.query_exists ())
                        continue;

                    var keyfile = new KeyFile ();
                    keyfile.load_from_file (metadata.peek_path (), KEEP_COMMENTS | KEEP_TRANSLATIONS);

                    var effective_platform = game.platform;

                    if (game.platform.platform == GAME_BOY_COLOR) {
                        Hs.GameBoyModel model;

                        if (keyfile.has_key ("Game Boy", "Model")) {
                            var model_str = keyfile.get_string ("Game Boy", "Model");
                            model = GameBoy.Model.from_string (model_str);
                        } else {
                            model = GAME_BOY_COLOR;
                        }

                        switch (model) {
                            case GAME_BOY:
                            case GAME_BOY_POCKET:
                                effective_platform = register.get_platform (GAME_BOY);
                                break;
                            case GAME_BOY_COLOR:
                            case GAME_BOY_ADVANCE:
                                effective_platform = register.get_platform (GAME_BOY_COLOR);
                                break;
                            case SUPER_GAME_BOY:
                            case SUPER_GAME_BOY_2:
                                effective_platform = register.get_platform (SUPER_GAME_BOY);
                                break;
                            default:
                                assert_not_reached ();
                        }
                    }

                    keyfile.set_string ("Metadata", "Platform", effective_platform.id);

                    keyfile.save_to_file (metadata.peek_path ());
                }
            } catch (Error e) {
                critical ("Failed to migrate snapshots for %s: %s", old_uid, e.message);

                yield FileUtils.delete_recursively (new_dir);
            }

            yield FileUtils.delete_recursively (old_dir);
        }
    }

    private async void migrate_mega_cd_32x_snapshots (File save_dir) throws Error {
        var library_games = Library.get_instance ().model;
        Game[] games = {};

        var old_platform = PlatformRegister.get_instance ().get_platform (MEGA_CD);

        uint n = library_games.get_n_items ();
        for (uint i = 0; i < n; i++) {
            var game = library_games.get_item (i) as Game;

            if (game.platform.platform == MEGA_CD_32X)
                games += game;
        }

        // We don't need to change the actual metadata, so just rename the directories
        foreach (var game in games) {
            var uid_base = game.uid.substring (game.platform.id.length, -1);
            var old_uid = @"$(old_platform.id)$uid_base";

            var old_dir = save_dir.get_child (old_uid);
            var new_dir = save_dir.get_child (game.uid);

            if (!old_dir.query_exists () || new_dir.query_exists ())
                continue;

            old_dir.move (new_dir, NONE);
        }
    }
}
