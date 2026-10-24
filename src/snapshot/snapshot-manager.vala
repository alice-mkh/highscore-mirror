// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SnapshotManager : Object {
    private const uint MAX_AUTOSAVES = 10;

    public enum TrimMode {
        AUTOSAVES,
        QUICK_SAVE,
        UNDO,
        BOOT_ONLY,
    }

    public Game game { get; construct; }
    public bool readonly { get; construct; }

    public Snapshot? quick_load_snapshot { get; set; }
    public Snapshot? undo_snapshot { get; set; }

    private ListStore snapshots;

    public bool scanned { get; private set; }

    private static Regex new_snapshot_regex = null;

    public SnapshotManager (Game game, bool readonly = false) {
        Object (game: game, readonly: readonly);
    }

    private File get_save_dir () {
        return SnapshotUtils.get_save_dir ().get_child (game.uid);
    }

    construct {
        snapshots = new ListStore (typeof (Snapshot));
    }

    private void check_compatible (
        Snapshot snapshot,
        Hs.CoreDescriptor[] cores,
        Firmware[] firmware
    ) throws Error {
        Hs.CoreDescriptor? used_core = null;

        if (!snapshot.reason.needs_state ()) {
            snapshot.set_incompatible (NO_STATE);
            return;
        }

        foreach (var core in cores) {
            if (core.id == snapshot.core_name) {
                used_core = core;
                break;
            }
        }

        if (used_core == null)
            snapshot.set_incompatible (CORE);

        if (used_core != null && used_core.state_version != snapshot.state_version)
            snapshot.set_incompatible (VERSION);

        if (firmware.length == 0)
            return;

        var keys = snapshot.firmware.get_keys_as_array ();
        if (keys.length == 0)
            return;

        foreach (var k in keys) {
            var snapshot_version = snapshot.firmware[k];
            Firmware? matching_firmware = null;

            foreach (var f in firmware) {
                if (k == f.nick) {
                    matching_firmware = f;
                    break;
                }
            }

            if (matching_firmware == null)
                continue;

            var current_version = matching_firmware.get_current_version ();
            var requirement = matching_firmware.get_requirement ();

            if (requirement == OPTIONAL && snapshot_version == null) {
                // Do nothing, optional firmware is optional for a reason
            } else if (current_version == null) {
                snapshot.set_incompatible (MISSING_FIRMWARE);
            } else if (current_version != snapshot_version) {
                snapshot.set_incompatible (DIFFERENT_FIRMWARE);
            }
        }
    }

    public async void scan () {
        if (scanned)
            return;

        var save_dir = get_save_dir ();
        if (unlikely (!save_dir.query_exists ()))
            return;

        scanned = true;

        Snapshot[] scanned_snapshots = {};

        new Thread<void> ("snapshots-scan-thread", () => {
            try {
                var enumerator = save_dir.enumerate_children (
                    FileAttribute.STANDARD_NAME + "," + FileAttribute.STANDARD_TYPE,
                    NONE
                );

                var registry = CoreRegistry.get_instance ();
                var cores = registry.find_cores_for_platform_or_adapters (
                    game.platform
                );

                var manager = FirmwareManager.get_instance ();
                var firmware = manager.list_firmware_for_platform_and_adapters (
                    game.platform
                );

                debug ("Scanning snapshots");

                for (var info = enumerator.next_file (); info != null; info = enumerator.next_file ()) {
                    if (info.get_file_type () != DIRECTORY)
                        continue;

                    var name = info.get_name ();
                    var child = save_dir.get_child (name);
                    var snapshot = new Snapshot (this, child);

                    if (unlikely (snapshot.is_empty ())) {
                        debug ("Snapshot %s is empty, skipping", name);
                        continue;
                    }

                    try {
                        snapshot.load_metadata ();
                    } catch (Error e) {
                        warning ("Invalid snapshot: %s", e.message);
                        continue;
                    }

                    if (unlikely (!snapshot.is_valid ())) {
                        debug ("Snapshot %s is invalid, skipping", name);
                        continue;
                    }

                    debug ("Found snapshot %s", name);

                    check_compatible (snapshot, cores, firmware);
                    scanned_snapshots += snapshot;
                }

                qsort_with_data<Snapshot> (scanned_snapshots, sizeof (Snapshot), (a, b) => {
                    return Snapshot.compare (a, b);
                });
            } catch (Error e) {
                critical ("Failed to enumerate snapshots: %s", e.message);
            }

            scan.callback ();
        });

        yield;

        snapshots.splice (0, 0, scanned_snapshots);
    }

    public async Snapshot? get_latest () {
        if (scanned) {
            if (snapshots.get_n_items () > 0)
                return snapshots.get_item (0) as Snapshot;

            return null;
        } else {
            var save_dir = get_save_dir ();
            if (!save_dir.query_exists ())
                return null;

            var latest = save_dir.get_child ("latest");
            if (unlikely (!latest.query_exists ())) {
                yield scan ();
                return yield get_latest ();
            }

            try {
                // Since latest is a symlink, resolve it first
                var info = yield latest.query_info_async (
                    FileAttribute.STANDARD_SYMLINK_TARGET, NONE
                );
                var target = info.get_symlink_target ();
                latest = save_dir.get_child (target);

                var snapshot = new Snapshot (this, latest);

                snapshot.load_metadata ();

                if (unlikely (!snapshot.is_valid ())) {
                    yield scan ();
                    return yield get_latest ();
                }

                var registry = CoreRegistry.get_instance ();
                var cores = registry.find_cores_for_platform_or_adapters (
                    game.platform
                );

                var manager = FirmwareManager.get_instance ();
                var firmware = manager.list_firmware_for_platform_and_adapters (
                    game.platform
                );

                check_compatible (snapshot, cores, firmware);

                return snapshot;
            } catch (Error e) {
                yield scan ();
                return yield get_latest ();
            }
        }
    }

    public ListStore get_snapshots () {
        return snapshots;
    }

    private Snapshot create_snapshot () throws Error {
        var date = new DateTime.now_utc ().format ("%FT%T");
        var save_dir = get_save_dir ().get_child (date);

        while (save_dir.query_exists ()) {
            date = @"$(date)_";
            save_dir = get_save_dir ().get_child (date);
        }

        var snapshot = new Snapshot (this, save_dir);
        snapshot.ensure_dir ();

        return snapshot;
    }

    public async Snapshot save_snapshot (
        Runner runner,
        ScreenshotProvider provider,
        SaveReason reason
    ) throws Error requires (!readonly) {
        var snapshot = create_snapshot ();

        string? name = null;
        if (reason == MANUAL)
            name = make_name ();

        yield runner.save_into_snapshot (
            snapshot, name, reason, provider
        );

        snapshots.insert_sorted (
            snapshot, (CompareDataFunc<Object>) Snapshot.compare
        );

        debug (
            "Saved snapshot %s (%s), reason: %s",
            snapshot.dir.get_basename (), name, reason.to_string ()
        );

        if (reason == LOAD || reason == RESTART)
            undo_snapshot = snapshot;
        else if (reason == MANUAL || reason == QUICK_SAVE)
            quick_load_snapshot = snapshot;

        var latest_dir = get_save_dir ().get_child ("latest");
        if (latest_dir.query_exists ())
            latest_dir.@delete (null);

        yield latest_dir.make_symbolic_link_async (
            snapshot.dir.get_basename (), 0, null
        );

        return snapshot;
    }

    public async void trim (TrimMode mode) throws Error {
        if (readonly || !scanned)
            return;

        uint n = snapshots.get_n_items ();
        uint n_remaining;
        SaveReason[] allowed_reasons = {};

        switch (mode) {
            case AUTOSAVES:
                n_remaining = MAX_AUTOSAVES;
                allowed_reasons += SaveReason.AUTOSAVE;
                allowed_reasons += SaveReason.CLOSE;
                break;
            case QUICK_SAVE:
                n_remaining = 1;
                allowed_reasons += SaveReason.QUICK_SAVE;
                break;
            case UNDO:
                n_remaining = 1;
                allowed_reasons += SaveReason.LOAD;
                allowed_reasons += SaveReason.RESTART;
                break;
            case BOOT_ONLY:
                n_remaining = 0;
                allowed_reasons += SaveReason.POWER_OFF;
                break;
            default:
                assert_not_reached ();
        }

        for (uint i = 0; i < n; i++) {
            var snapshot = snapshots.get_item (i) as Snapshot;

            if (!(snapshot.reason in allowed_reasons))
                continue;

            if (n_remaining > 0) {
                n_remaining--;
                continue;
            }

            yield delete_snapshot (snapshot);
            i--;
            n--;
        }
    }

    public async void delete_snapshot (Snapshot snapshot) throws Error requires (!readonly) {
        uint index;
        if (unlikely (!snapshots.find (snapshot, out index))) {
            critical ("Trying to delete a nonexistent snapshot");
            return;
        }

        snapshots.remove (index);

        if (snapshot == quick_load_snapshot)
           quick_load_snapshot = null;

        if (snapshot == undo_snapshot)
           undo_snapshot = null;

        yield snapshot.delete_files ();

        debug (
           "Deleted snapshot %s (%s)",
           snapshot.dir.get_basename (), snapshot.name
        );
    }

    public bool is_valid_name (string name) {
        var stripped_name = name.strip ();

        if (stripped_name == "" || stripped_name == _("Autosave"))
            return false;

        uint n = snapshots.get_n_items ();

        for (uint i = 0; i < n; i++) {
            var snapshot = snapshots.get_item (i) as Snapshot;

            if (snapshot.name == stripped_name)
                return false;
        }

        return true;
    }

    private string make_name () {
        if (unlikely (new_snapshot_regex == null)) {
            try {
                new_snapshot_regex = new Regex (_("New Snapshot %s").printf ("([1-9]\\d*)"));
            } catch (Error e) {
                error ("Invalid regex: %s", e.message);
            }
        }

        var numbers = new List<int> ();
        uint n = snapshots.get_n_items ();

        for (uint i = 0; i < n; i++) {
            var snapshot = snapshots.get_item (i) as Snapshot;
            if (snapshot.name == null)
                continue;

            MatchInfo match_info = null;
            if (new_snapshot_regex.match (snapshot.name, 0, out match_info)) {
                var number = match_info.fetch (1);
                numbers.prepend (int.parse (number));
            }
        }

        numbers.sort ((a, b) => a - b);

        int next_number = 1;

        foreach (var number in numbers) {
            if (number != next_number)
                break;

            next_number++;
        }

        return _("New Snapshot %s").printf (next_number.to_string ());
    }
}
