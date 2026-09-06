// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/backup-restore/preferences-backup-restore-page.ui")]
internal class Highscore.PreferencesBackupRestorePage : Adw.NavigationPage {
    private async File? select_backup_destination (Cancellable cancellable, string name) throws Error {
        var file_filter = new Gtk.FileFilter ();
        file_filter.add_suffix ("tar.gz");

        var current_time = new DateTime.now_local ();
        var creation_time = current_time.format ("%Y-%m-%d-%H-%M-%S");
        var file_name = @"$name - $creation_time.tar.gz";

        var dialog = new Gtk.FileDialog () {
            title = _("Save Backup"),
            default_filter = file_filter,
            initial_name = file_name,
            modal = true,
        };

        var window = get_root () as Gtk.Window;
        File? file = null;

        try {
            file = yield dialog.save (window, cancellable);
        } catch (Gtk.DialogError e) {
        }

        return file;
    }

    private async File? open_backup (Cancellable cancellable) throws Error {
        var file_filter = new Gtk.FileFilter ();
        file_filter.add_suffix ("tar.gz");

        var dialog = new Gtk.FileDialog () {
            title = _("Select Backup"),
            accept_label = _("Select"),
            default_filter = file_filter,
            modal = true,
        };

        var window = get_root () as Gtk.Window;
        File? file = null;

        try {
            file = yield dialog.open (window, null);
        } catch (Gtk.DialogError e) {
        }

        return file;
    }

    private async void backup_snapshots (Cancellable cancellable) throws Error {
        var saves_dir = SnapshotUtils.get_save_dir ();
        if (!saves_dir.query_exists ()) {
            WidgetUtils.show_toast (this, new Adw.Toast (_("No snapshots to back up")));
            return;
        }

        var file = yield select_backup_destination (
            cancellable, _("Highscore Snapshots")
        );
        if (file == null)
            return;

        var writer = new ArchiveWriter (file, cancellable);
        writer.add_file (saves_dir, null);

        if (cancellable.is_cancelled ())
            return;

        var window = get_root () as Gtk.Window;
        var progress_dialog = new ProgressDialog (
            cancellable, _("Creating Snapshot Backup")
        );
        writer.bind_property ("progress", progress_dialog, "progress", SYNC_CREATE);
        progress_dialog.present (window);

        try {
            yield writer.write ();
        } finally {
            progress_dialog.finish ();
            show_backup_created_toast (file);
        }
    }

    [GtkCallback]
    private async void backup_snapshots_clicked_cb () {
        var cancellable = new Cancellable ();
        try {
            yield backup_snapshots (cancellable);
        } catch (Error e) {
            if (e.domain == IOError.quark () && e.code == IOError.CANCELLED)
                return;

            cancellable.cancel ();
            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Backup failed: %s"), e.message
            ));
            critical ("Backup failed: %s", e.message);
        }
    }

    private inline File get_restore_dir () {
        var path = Path.build_filename (
            Environment.get_user_cache_dir (),
            "highscore",
            "save-restore"
        );

        return File.new_for_path (path);
    }

    private inline async void delete_restore_dir () throws Error {
        var dir = get_restore_dir ();

        if (dir.query_exists ())
            yield FileUtils.delete_recursively (dir);
    }

    private async bool warn_overwrite_snapshots () throws Error {
        var save_dir = SnapshotUtils.get_save_dir ();

        // If there are no saves, then there's no need to warn the user that the
        // restore operation is destructive.
        if (!save_dir.query_exists ())
            return true;

        // Ditto here.
        var enumerator = yield save_dir.enumerate_children_async (
            FileAttribute.STANDARD_NAME, 0
        );
        FileInfo dir_info;
        if ((dir_info = enumerator.next_file ()) == null)
            return true;

        var dialog = new Adw.AlertDialog (
            _("Replace Existing Snapshots?"),
            _("Restoring a backup will delete all existing snapshots and cannot be undone. Continue anyway?")
        );

        dialog.add_response ("cancel", _("_Keep Existing Snapshots"));
        dialog.add_response ("continue", _("_Replace Snapshots"));

        dialog.set_response_appearance ("continue", DESTRUCTIVE);

        dialog.default_response = "cancel";

        var window = get_root () as Gtk.Window;
        var response = yield dialog.choose (window, null);

        return response == "continue";
    }

    private async void extract_snapshots (
        ProgressDialog progress_dialog,
        Cancellable cancellable
    ) throws Error {
        var file = yield open_backup (cancellable);
        if (file == null) {
            cancellable.cancel ();
            return;
        }

        var restore_dir = get_restore_dir ();
        var extractor = new ArchiveExtractor (file, restore_dir, cancellable);
        extractor.bind_property ("progress", progress_dialog, "progress", SYNC_CREATE);

        var window = get_root () as Gtk.Window;
        progress_dialog.present (window);

        yield extractor.extract ();
    }

    private async void restore_snapshots () throws Error {
        var template = Path.build_filename (
            Environment.get_user_cache_dir (),
            "highscore",
            "saves-old-XXXXXX"
        );
        template = DirUtils.mkdtemp (template);

        var tmp_dir = File.new_for_path (template);
        yield tmp_dir.delete_async ();

        var save_dir = SnapshotUtils.get_save_dir ();
        yield save_dir.move_async (tmp_dir, NONE, Priority.DEFAULT, null, null);

        var restore_dir = get_restore_dir ();
        yield restore_dir.move_async (save_dir, NONE, Priority.DEFAULT, null, null);

        // Apply migrations since we might have restored an older version
        yield SnapshotMigrations.migrate (restore_dir);

        // The rationale for this is that if the deletion process of old data is
        // aborted due to a crash, we want to be able to resume deletion at a
        // later point. We can't do that with temporary directories, where the
        // name isn't known ahead of time. The logic of snapshot restoration
        // already tries to delete the restore directory when starting a new
        // restoration, so it's safest to move the old data there before
        // attempting to delete it.
        yield tmp_dir.move_async (restore_dir, NONE, Priority.DEFAULT, null, null);

        if (restore_dir.query_exists ())
            yield FileUtils.delete_recursively (restore_dir);
    }

    [GtkCallback]
    private async void restore_snapshots_clicked_cb () {
        var cancellable = new Cancellable ();
        ProgressDialog? progress_dialog = null;

        try {
            // If, due to an application crash, a restore was not finished, it's
            // best to delete the restore directory now. Just in case.
            yield delete_restore_dir ();

            if (!yield warn_overwrite_snapshots ())
                return;

            progress_dialog = new ProgressDialog (
                cancellable, _("Restoring Snapshot Backup")
            );

            yield extract_snapshots (progress_dialog, cancellable);

            // This operation is atomic and cannot be cancelled.
            yield restore_snapshots ();
        } catch (Error e) {
            if (e.domain == IOError.quark () && e.code == IOError.CANCELLED)
                return;

            cancellable.cancel ();
            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Restore failed: %s"), e.message
            ));
            critical ("Restore failed: %s", e.message);
        } finally {
            if (progress_dialog != null)
                progress_dialog.finish ();
        }
    }

    private async void backup_firmware (Cancellable cancellable) throws Error {
        var data_dir = Environment.get_user_data_dir ();
        var bios_path = Path.build_filename (data_dir, "highscore", "bios");
        var bios_dir = File.new_for_path (bios_path);

        if (!bios_dir.query_exists ()) {
            WidgetUtils.show_toast (this, new Adw.Toast (
                _("No firmware to back up")
            ));
            return;
        }

        var file = yield select_backup_destination (
            cancellable, _("Highscore Firmware")
        );
        if (file == null)
            return;

        var writer = new ArchiveWriter (file, cancellable);
        writer.add_file (bios_dir, null);

        var window = get_root () as Gtk.Window;
        var progress_dialog = new ProgressDialog (
            cancellable, _("Creating Firmware Backup")
        );
        writer.bind_property ("progress", progress_dialog, "progress", SYNC_CREATE);
        progress_dialog.present (window);

        try {
            yield writer.write ();
        } finally {
            progress_dialog.finish ();
            show_backup_created_toast (file);
        }
    }

    private async void backup_created_show_in_files_cb (File file) {
        var launcher = new Gtk.FileLauncher (file);
        var window = get_root () as Gtk.Window;

        try {
            yield launcher.open_containing_folder (window, null);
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

    private void show_backup_created_toast (File file) {
        var toast = new Adw.Toast (_("Backup Created")) {
            button_label = _("Show in Files"),
        };

        toast.button_clicked.connect (() => {
            backup_created_show_in_files_cb.begin (file);
        });

        WidgetUtils.show_toast (this, toast);
    }

    [GtkCallback]
    private async void backup_firmware_clicked_cb () {
        var cancellable = new Cancellable ();

        try {
            yield backup_firmware (cancellable);
        } catch (Error e) {
            if (e.domain == IOError.quark () && e.code == IOError.CANCELLED)
                return;

            cancellable.cancel ();
            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Backup failed: %s"), e.message
            ));
            critical ("Backup failed: %s", e.message);
        }
    }

    private async void restore_firmware (Cancellable cancellable) throws Error {
        var file = yield open_backup (cancellable);
        if (file == null) {
            cancellable.cancel ();
            return;
        }

        var restore_dir = get_restore_dir ();
        var extractor = new ArchiveExtractor (file, restore_dir, cancellable);

        var window = get_root () as Gtk.Window;
        var progress_dialog = new ProgressDialog (
            cancellable, _("Extracting Firmware Backup")
        );
        extractor.bind_property ("progress", progress_dialog, "progress", SYNC_CREATE);

        var manager = FirmwareManager.get_instance ();

        try {
            progress_dialog.present (window);

            yield extractor.extract ();

            var enumerator = yield restore_dir.enumerate_children_async (
                FileAttribute.STANDARD_NAME + "," + FileAttribute.STANDARD_TYPE, 0
            );

            FileInfo file_info;
            while ((file_info = enumerator.next_file ()) != null) {
                if (cancellable.is_cancelled ())
                    break;

                if (file_info.get_file_type () == DIRECTORY)
                    continue;

                var child = restore_dir.get_child (file_info.get_name ());

                yield manager.install_firmware (child);
            }

            yield delete_restore_dir ();
        } finally {
            progress_dialog.finish ();
        }
    }

    [GtkCallback]
    private async void restore_firmware_clicked_cb () {
        var cancellable = new Cancellable ();

        try {
            // If, due to an application crash, a restore was not finished, it's
            // best to delete the restore directory now. Just in case.
            yield delete_restore_dir ();
            yield restore_firmware (cancellable);
        } catch (Error e) {
            if (e.domain == IOError.quark () && e.code == IOError.CANCELLED)
                return;

            cancellable.cancel ();
            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Restore failed: %s"), e.message
            ));
            critical ("Restore failed: %s", e.message);
        }
    }
}
