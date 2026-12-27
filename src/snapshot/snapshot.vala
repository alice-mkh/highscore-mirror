// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Snapshot : Object {
    [Flags]
    public enum IncompatibleFlags {
        CORE,
        VERSION,
        DIFFERENT_FIRMWARE,
        MISSING_FIRMWARE,
        NO_STATE,
    }

    public struct ControllerData {
        string? id;
        string[] disabled_controls;
    }

    public unowned SnapshotManager manager { get; construct; }
    public File dir { get; construct; }

    public DateTime creation_date { get; private set; }
    public Platform platform { get; private set; }
    public string core_name { get; private set; }
    public string core_version { get; private set; }
    public string? core_commit { get; private set; }
    public int state_version { get; private set; }
    public string? name { get; set; }
    public SaveReason reason { get; private set; }
    public IncompatibleFlags incompatible_flags { get; private set; }

    private Frame? frame;

    public HashTable<string, string?> firmware { get; private set; }
    public SnapshotPlatformMetadata? platform_metadata { get; private set; }

    private bool block_metadata_writes;
    private ControllerData[] controllers;

    private Gdk.Texture? screenshot = null;

    public Snapshot (SnapshotManager manager, File dir) {
        Object (manager: manager, dir: dir);
    }

    construct {
        notify["name"].connect (() => {
            if (block_metadata_writes)
                return;

            // Automatic snapshots with a name become persistent
            if (name != null)
                reason = MANUAL;

            try {
                write_metadata ();
            } catch (Error e) {
                critical ("Failed to update snapshot name: %s", e.message);
            }
        });

        firmware = new HashTable<string, string?> (str_hash, str_equal);

        controllers = {};
    }

    private File get_save_location () {
        return dir.get_child ("save");
    }

    public File get_savestate_file () {
        return dir.get_child ("savestate");
    }

    private File get_screenshot_file () {
        return dir.get_child ("screenshot");
    }

    private File get_metadata_file () {
        return dir.get_child ("metadata");
    }

    public bool is_empty () {
        return !get_metadata_file ().query_exists ();
    }

    public bool is_valid () {
        if (!dir.query_exists ())
            return false;

        if (!get_metadata_file ().query_exists ())
            return false;

        bool has_valid_state = has_state () && get_screenshot_file ().query_exists ();

        if (reason.needs_state () && !has_valid_state)
            return false;

        return true;
    }

    public bool has_state () {
        return get_savestate_file ().query_exists ();
    }

    public void ensure_dir () throws Error {
        if (!dir.query_exists ())
            dir.make_directory_with_parents ();
    }

    public string get_savestate_path () {
        return get_savestate_file ().get_path ();
    }

    public async void save_data (File location) throws Error {
        if (!location.query_exists ())
            return;

        var file = get_save_location ();

        if (file.query_exists ())
            yield FileUtils.delete_recursively (file);

        yield FileUtils.copy_recursively (location, file);
    }

    public async void load_data (File location) throws Error {
        var file = get_save_location ();

        if (location.query_exists ())
            yield FileUtils.delete_recursively (location);

        if (file.query_exists ())
            yield FileUtils.copy_recursively (file, location);
    }

    public Gdk.Texture get_screenshot () throws Error {
        if (unlikely (screenshot == null)) {
            var file = get_screenshot_file ();

            screenshot = ImageUtils.load_from_file (file);
        }

        return screenshot;
    }

    private async void save_screenshot (Frame frame) throws Error {
        var texture = frame.texture;

        uint8[] data = new uint8[texture.width * texture.height * 4];
        texture.download (data, texture.width * 4);
        var bytes = new Bytes.take (data);

        var creator = new Gly.Creator ("image/png");
        creator.add_frame (
            texture.width, texture.height, B8G8R8A8_PREMULTIPLIED, bytes
        );

        var image = yield creator.create_async (null);
        var encoded_bytes = image.get_data ();

        var file = get_screenshot_file ();
        yield file.replace_contents_bytes_async (
            encoded_bytes, null, false, REPLACE_DESTINATION, null, null
        );

        screenshot = texture;
    }

    public void load_metadata () throws Error {
        var metadata_file = get_metadata_file ();

        var keyfile = new KeyFile ();
        keyfile.load_from_file (metadata_file.get_path (), KeyFileFlags.NONE);

        var date_str = keyfile.get_string ("Metadata", "Creation Date");
        creation_date = new DateTime.from_iso8601 (date_str, null) ?? new DateTime.now ();

        if (keyfile.has_key ("Metadata", "Name")) {
            block_metadata_writes = true;
            try {
                name = keyfile.get_string ("Metadata", "Name");
            } catch (Error e) {
                block_metadata_writes = false;
                throw e;
            }
            block_metadata_writes = false;
        }

        if (likely (keyfile.has_key ("Metadata", "Save Reason"))) {
            var reason_str = keyfile.get_string ("Metadata", "Save Reason");
            var reason = SaveReason.from_string (reason_str);

            if (likely (reason != null)) {
                this.reason = reason;
            } else {
                warning ("Unknown save reason: %s", reason_str);
                reason = MANUAL;
            }
        } else if (keyfile.has_key ("Metadata", "Automatic") &&
                   keyfile.get_boolean ("Metadata", "Automatic")) {
            // Support the old autosave key
            reason = AUTOSAVE;
        } else {
            reason = MANUAL;
        }

        if (likely (keyfile.has_key ("Metadata", "Platform"))) {
            var platform_str = keyfile.get_string ("Metadata", "Platform");
            var registry = PlatformRegistry.get_instance ();

            platform = registry.get_platform_by_id (platform_str) ?? manager.game.platform;
        } else if (reason.needs_state ()) {
            platform = guess_platform () ?? manager.game.platform;
        } else {
            platform = manager.game.platform;
        }

        if (manager.game != null)
            platform_metadata = manager.game.platform.create_snapshot_metadata ();

        if (reason.needs_state ()) {
            core_name = keyfile.get_string ("Metadata", "Core");

            if (likely (keyfile.has_key ("Metadata", "Core Version")))
                core_version = keyfile.get_string ("Metadata", "Core Version");
            else
                core_version = "";

            if (likely (keyfile.has_key ("Metadata", "Core Commit")))
                core_commit = keyfile.get_string ("Metadata", "Core Commit");
            else
                core_commit = null;

            if (likely (keyfile.has_key ("Metadata", "State Version")))
                state_version = keyfile.get_integer ("Metadata", "State Version");
            else
                state_version = 0;

            if (likely (keyfile.has_group ("Controllers") || keyfile.has_group ("Disabled Controls"))) {
                ControllerData[] controllers = {};

                for (int i = 0; i < InputDeviceManager.N_PLAYERS; i++) {
                    var key_name = @"Player $(i + 1)";

                    ControllerData data = {};

                    if (keyfile.has_group ("Controllers") && keyfile.has_key ("Controllers", key_name))
                        data.id = keyfile.get_string ("Controllers", key_name);
                    else
                        data.id = null;

                    if (keyfile.has_group ("Disabled Controls") && keyfile.has_key ("Disabled Controls", key_name))
                        data.disabled_controls = keyfile.get_string_list ("Disabled Controls", key_name);
                    else
                        data.disabled_controls = {};

                    controllers += data;
                }

                this.controllers = controllers;
            } else {
                controllers = {};
            }

            if (keyfile.has_group ("Firmware")) {
                foreach (var k in keyfile.get_keys ("Firmware")) {
                    var id = keyfile.get_string ("Firmware", k);

                    if (unlikely (id.has_suffix (";"))) {
                        var sums = keyfile.get_string_list ("Firmware", k);

                        if (sums.length != 2)
                            continue;

                        var manager = FirmwareManager.get_instance ();
                        var firmware_list = manager.list_firmware_for_platform_and_adapters (
                            platform
                        );

                        Firmware? matching_firmware = null;

                        foreach (var f in firmware_list) {
                            if (f.nick == k) {
                                matching_firmware = f;
                                break;
                            }
                        }

                        if (matching_firmware == null)
                            continue;

                        var md5 = sums[0];
                        var sha512 = sums[1];

                        firmware[k] = matching_firmware.find_version (md5, sha512);
                        continue;
                    }

                    if (id == "none") {
                        firmware[k] = null;
                        continue;
                    }

                    firmware[k] = id;
                }
            }

            if (likely (keyfile.has_group ("Screenshot")))
                frame = load_frame (keyfile);

            if (platform_metadata != null)
                platform_metadata.load (keyfile);
        } else {
            core_name = "";
            core_version = "";
            core_commit = null;
            state_version = -1;
            controllers = {};
            frame = null;
        }
    }

    private Frame load_frame (KeyFile keyfile) throws Error {
        var group = "Screenshot";
        var overscan_group = "Overscan";
        var colorburst_group = "Colorburst";

        string? region_str = null;
        Hs.Region region;

        if (likely (keyfile.has_key (group, "Region")))
            region_str = keyfile.get_string (group, "Region");
        else if (keyfile.has_key ("Metadata", "Region"))
            region_str = keyfile.get_string ("Metadata", "Region");

        if (region_str == "NTSC")
            region = NTSC;
        else if (region_str == "PAL")
            region = PAL;
        else
            region = UNKNOWN;

        bool flipped = keyfile.get_boolean (group, "Flipped");
        double aspect_ratio = keyfile.get_double (group, "Aspect Ratio");

        Hs.InterlacingMode interlacing = NONE;

        if (likely (keyfile.has_key (group, "Interlacing"))) {
            int field = keyfile.get_integer (group, "Interlacing");

            if (field == 0)
                interlacing = ODD_FIELD;
            else if (field == 1)
                interlacing = EVEN_FIELD;
            else
                interlacing = NONE;
        }

        double audio_level = 0.0;

        if (likely (keyfile.has_key (group, "Audio Level")))
            audio_level = keyfile.get_double (group, "Audio Level");
        else if (keyfile.has_key (group, "Volume"))
            audio_level = keyfile.get_double (group, "Volume");

        Colorburst colorburst = {};

        if (likely (keyfile.has_group (colorburst_group))) {
            colorburst.cycle_length = keyfile.get_double (colorburst_group, "Cycle Length");
            colorburst.line_offset  = keyfile.get_double (colorburst_group, "Line Offset");
            colorburst.field_offset = keyfile.get_double (colorburst_group, "Frame Offset");
        } else {
            if (!get_screenshot_file ().query_exists ()) {
                colorburst = { 0, 0, 0 };
            } else {
                var screen_set = platform.create_screen_set (
                    DISPLAY, manager.game, null, this
                );

                int phase;

                if (keyfile.has_key (group, "Colorburst Phase"))
                    phase = keyfile.get_integer (group, "Colorburst Phase");
                else
                    phase = 0;

                int width = get_screenshot ().width;

                colorburst = Colorburst.get_fallback (
                    screen_set, region, phase, width
                );
            }
        }

        Hs.Border overscan = {};

        if (likely (keyfile.has_group (overscan_group))) {
            int top    = keyfile.get_integer (overscan_group, "Top");
            int bottom = keyfile.get_integer (overscan_group, "Bottom");
            int left   = keyfile.get_integer (overscan_group, "Left");
            int right  = keyfile.get_integer (overscan_group, "Right");

            overscan.init_full (top, bottom, left, right);
        } else {
            overscan.init (0, 0);
        }

        return new Frame (
            null, -1, -1, region, aspect_ratio, flipped,
            interlacing, overscan, colorburst, audio_level
        );
    }

    public async void save_metadata (
        DateTime creation_date,
        Platform platform,
        Hs.CoreDescriptor core,
        string? name,
        SaveReason reason,
        ControllerData[] controllers,
        Runner.UsedFirmware[] firmware,
        Frame? frame,
        SnapshotPlatformMetadata? platform_metadata
    ) throws Error {
        block_metadata_writes = true;

        this.creation_date = creation_date;
        this.platform = platform;
        this.core_name = core.id;
        this.core_version = core.version;
        this.core_commit = core.commit;
        this.state_version = (int) core.state_version;
        this.name = name;
        this.reason = reason;
        this.controllers = controllers;
        this.frame = frame;
        this.platform_metadata = platform_metadata;

        foreach (var f in firmware)
            this.firmware[f.firmware.nick] = f.version;

        block_metadata_writes = false;

        if (likely (frame != null)) {
            assert (frame.texture != null);
            yield save_screenshot (frame);
            this.frame = frame.replace_texture (screenshot, true);
        }

        write_metadata ();
    }

    private void write_metadata () throws Error {
        var keyfile = new KeyFile ();

        keyfile.set_string ("Metadata", "Creation Date", creation_date.to_string ());
        keyfile.set_string ("Metadata", "Platform", platform.id);
        keyfile.set_string ("Metadata", "Save Reason", reason.to_string ());

        if (name != null)
            keyfile.set_string ("Metadata", "Name", name);

        if (reason.needs_state ()) {
            keyfile.set_string ("Metadata", "Core", core_name);
            keyfile.set_string ("Metadata", "Core Version", core_version);
            if (likely (core_commit != null))
                keyfile.set_string ("Metadata", "Core Commit", core_commit);

            keyfile.set_integer ("Metadata", "State Version", state_version);

            foreach (var k in firmware.get_keys ())
                keyfile.set_string ("Firmware", k, firmware[k] ?? "none");

            for (int i = 0; i < controllers.length; i++) {
                if (controllers[i].id != null)
                    keyfile.set_string ("Controllers", @"Player $(i + 1)", controllers[i].id);

                if (controllers[i].disabled_controls.length > 0) {
                    keyfile.set_string_list (
                        "Disabled Controls", @"Player $(i + 1)", controllers[i].disabled_controls
                    );
                }
            }

            if (likely (frame != null))
                write_frame (keyfile, frame);

            if (platform_metadata != null)
                platform_metadata.save (keyfile);
        }

        var metadata_file = get_metadata_file ();

        if (metadata_file.query_exists ())
            metadata_file.@delete ();

        keyfile.save_to_file (metadata_file.get_path ());
    }

    private void write_frame (KeyFile keyfile, Frame frame) throws Error {
        var group = "Screenshot";
        var overscan_group = "Overscan";
        var colorburst_group = "Colorburst";

        switch (frame.region) {
            case NTSC:
                keyfile.set_string (group, "Region", "NTSC");
                break;
            case PAL:
                keyfile.set_string (group, "Region", "PAL");
                break;
            default:
                break;
        }

        keyfile.set_boolean (group, "Flipped", frame.flipped);
        keyfile.set_double (group, "Aspect Ratio", frame.aspect_ratio);

        switch (frame.interlacing) {
            case ODD_FIELD:
                keyfile.set_integer (group, "Interlacing", 0);
                break;
            case EVEN_FIELD:
                keyfile.set_integer (group, "Interlacing", 1);
                break;
            case NONE:
                keyfile.set_integer (group, "Interlacing", -1);
                break;
            default:
                assert_not_reached ();
        }

        keyfile.set_double (group, "Audio Level", frame.audio_level);

        keyfile.set_double (colorburst_group, "Cycle Length", frame.colorburst.cycle_length);
        keyfile.set_double (colorburst_group, "Line Offset",  frame.colorburst.line_offset);
        keyfile.set_double (colorburst_group, "Frame Offset", frame.colorburst.field_offset);

        keyfile.set_integer (overscan_group, "Top",    frame.overscan.top);
        keyfile.set_integer (overscan_group, "Bottom", frame.overscan.bottom);
        keyfile.set_integer (overscan_group, "Left",   frame.overscan.left);
        keyfile.set_integer (overscan_group, "Right",  frame.overscan.right);
    }

    public void set_incompatible (IncompatibleFlags flags) {
        incompatible_flags |= flags;
    }

    public bool is_compatible () {
        return incompatible_flags == 0;
    }

    private Platform? guess_platform () {
        if (core_name == null)
            return null;

        var core = CoreRegistry.get_instance ().get_core (core_name);
        if (core == null)
            return null;

        var core_platforms = core.get_platforms ();

        if (manager.game.platform.platform in core_platforms)
            return manager.game.platform;

        var adapters = manager.game.platform.get_adapter_platforms ();

        foreach (var adapter in adapters) {
            if (adapter.platform in core_platforms)
                return adapter;
        }

        return null;
    }

    public uint get_n_controllers () {
        return controllers.length;
    }

    public string? get_controller_id (uint player) {
        if (player >= controllers.length)
            return null;

        return controllers[player].id;
    }

    public string[] get_disabled_controls (uint player) {
        if (player >= controllers.length)
            return {};

        return controllers[player].disabled_controls;
    }

    public Frame? get_frame () throws Error {
        if (frame == null)
            return null;

        if (unlikely (frame.texture == null))
            frame = frame.replace_texture (get_screenshot (), true);

        return frame;
    }

    public Colorburst? get_colorburst () {
        return frame?.colorburst;
    }

    public async void delete_files () throws Error {
        yield FileUtils.delete_recursively (dir);

        screenshot = null;
    }

    public static int compare (Snapshot s1, Snapshot s2) {
        /* Inverting because we present snapshots newest to oldest */
        return -s1.creation_date.compare (s2.creation_date);
    }
}
