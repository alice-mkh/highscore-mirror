// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Runner : Object {
    public enum CursorType {
        DEFAULT,
        CROSSHAIR,
    }

    public signal void stopped (string? error);
    public signal void redraw ();
    public signal void dmabuf_changed ();
    public signal void loading_snapshot (Snapshot snapshot);
    public signal void controller_changed (uint player);
    public signal void controls_enabled_changed (uint player);
    public signal void show_toast (Adw.Toast toast);
    public signal void power_off ();
    public signal void show_notification (NotificationPopup popup);

    public signal void restart ();
    public signal void quick_save ();
    public signal void quick_load ();
    public signal void undo ();
    public signal void screenshot ();

    public signal void home_pressed ();

    public bool fast_forward { get; set; }
    public bool slow_motion { get; set; }

    private uint last_current_media;
    public uint current_media { get; set; }
    public uint media_length { get; private set; }

    public unowned Hs.CoreDescriptor core { get; construct; }
    public Platform platform { get; construct; }
    public Game game { get; construct; }
    public Snapshot? initial_snapshot { get; construct; }
    public bool load_on_startup { get; construct; }

    public bool uses_pointer { get; private set; }
    public bool running { get; private set; }
    public bool paused { get; private set; }
    public bool pausing { get; private set; }
    public bool resuming { get; private set; }
    public bool loading { get; private set; default = true; }
    public ScreenSet screen_set { get; private set; }

    public PerformanceInfo? performance { get; private set; }

    private Frame[] frames;

    private RunnerProcess process;
    private RunnerProxy proxy;
    private InputHandler input_handler;

    public SharedInputBuffer input_buffer { get; private set; }
    public RunnerDelegate delegate { get; private set; }
    public string view_name { get; set; }
    public string secondary_view_name { get; set; }

    public int n_rumble_indicators { get; private set; }
    public string? touch_overlay_name { get; private set; }
    public int touch_player { get; private set; }

    public double audio_volume { get; set; }
    public bool audio_mute { get; set; }
    public double fast_forward_speed { get; set; }
    public double slow_motion_speed { get; set; }

    private SharedVideoBuffer[] video_buffers;
    private Dmabuf[]? dmabufs;

    private bool changing_render_mode;

    private File save_location;
    private Snapshot? loading_state;

    private Screen[] screens;
    private CursorType[] screen_cursors;

    private uint[] redraw_idle_ids;

    private int frame_number;

    private bool wants_to_pause;
    private bool wants_to_resume;

    private GameSettings settings;

    public struct UsedFirmware {
        Firmware firmware;
        string? version;
    }

    private UsedFirmware[] used_firmware;

    public Runner (
        Hs.CoreDescriptor core,
        Platform platform,
        Game game,
        Snapshot? initial_snapshot,
        bool will_show_snapshot
    ) {
        Object (
            core: core,
            platform: platform,
            game: game,
            initial_snapshot: initial_snapshot,
            load_on_startup: will_show_snapshot
        );

        settings = game.get_settings ();

        settings.bind_property ("audio-volume", this, "audio-volume", SYNC_CREATE);
        settings.bind_property ("audio-mute", this, "audio-mute", SYNC_CREATE);
        settings.bind_property ("fast-forward-speed", this, "fast-forward-speed", SYNC_CREATE);
        settings.bind_property ("slow-motion-speed", this, "slow-motion-speed", SYNC_CREATE);

        notify["audio-volume"].connect (settings_changed_cb);
        notify["audio-mute"].connect (settings_changed_cb);

        notify["fast-forward-speed"].connect (update_speed);
        notify["fast-forward"].connect (update_speed);

        notify["slow-motion-speed"].connect (update_speed);
        notify["slow-motion"].connect (update_speed);

        process = new RunnerProcess (
            game.title, core.file.peek_path (), platform.platform
        );

        process.stopped.connect (error => {
            running = false;

            if (unlikely (error != null))
                stopped (error);
        });

        input_handler = new InputHandler (this);

        bind_property ("paused", input_handler, "paused", SYNC_CREATE);

        n_rumble_indicators = input_handler.n_rumble_indicators;
        input_handler.notify["n-rumble-indicators"].connect (() => {
            n_rumble_indicators = input_handler.n_rumble_indicators;
        });

        touch_player = input_handler.touch_player;
        input_handler.notify["touch-player"].connect (() => {
            touch_player = input_handler.touch_player;
        });

        touch_overlay_name = input_handler.touch_overlay_name;
        input_handler.notify["touch-overlay-name"].connect (() => {
            touch_overlay_name = input_handler.touch_overlay_name;
        });

        input_handler.pointer_input_changed.connect (update_pointer_input);

        input_handler.home_pressed.connect (() => {
            if (!paused)
                home_pressed ();
        });

        input_handler.controller_changed.connect (player => {
            controller_changed (player);
        });

        delegate = platform.create_runner_delegate (this);

        screen_set = platform.create_screen_set (
            DISPLAY, game, this, will_show_snapshot ? initial_snapshot : null
        );

        screens = screen_set.get_screens ();

        screen_cursors = {};
        foreach (var screen in screens)
            screen_cursors += CursorType.DEFAULT;

        update_pointer_input ();

        if (will_show_snapshot) {
            loading_state = initial_snapshot;

            uint active_length = 0;

            for (uint i = 0; i < initial_snapshot.get_n_controllers (); i++) {
                var id = initial_snapshot.get_controller_id (i);
                if (id != null) {
                    set_controller (i, id);
                    active_length = i;
                } else {
                    input_handler.reset_controller (i);
                }

                controls_enabled_changed (i);
            }

            for (uint i = active_length + 1; i < get_max_players (); i++)
                input_handler.reset_controller (i);
        }

        used_firmware = {};
    }

    private void settings_changed_cb () {
        update_settings.begin ();
    }

    private async void update_settings () throws Error {
        yield proxy.set_settings (audio_volume, audio_mute);
    }

    ~Runner () {
        foreach (uint id in redraw_idle_ids) {
            if (id > 0)
                Source.remove (id);
        }
    }

    public Object? get_platform_proxy (Hs.Platform platform) {
        if (unlikely (process == null))
            return null;

        return process.get_platform_proxy (platform);
    }

    private void update_pointer_input () {
        uses_pointer = input_handler.uses_pointer;

        for (int i = 0; i < screens.length; i++) {
            var screen = screens[i];

            if (input_handler.handles_screen (screen.id))
                screen_cursors[i] = CROSSHAIR;
            else
                screen_cursors[i] = DEFAULT;
        }
    }

    private async void start_process () throws Error {
        yield process.start ();

        proxy = process.proxy;

        yield update_settings ();

        input_buffer = new SharedInputBuffer (yield proxy.get_input_buffer ());

        video_buffers = {};
        redraw_idle_ids = {};
        frames = {};

        int n = yield proxy.get_n_video_buffers ();
        for (int i = 0; i < n; i++) {
            video_buffers += new SharedVideoBuffer (yield proxy.get_video_buffer (i));
            redraw_idle_ids += 0;
            frames += null;
        }

        proxy.render_mode_changed.connect (is_dmabuf => {
            change_render_mode.begin (is_dmabuf);
        });

        running = true;

        proxy.redraw.connect (which => {
            if (redraw_idle_ids[which] > 0 || changing_render_mode)
                return;

            redraw_idle_ids[which] = Idle.add (() => {
                handle_redraw (which);
                return Source.REMOVE;
            });
        });

        proxy.rumble.connect ((player, strong_magnitude, weak_magnitude, milliseconds) => {
            if (!paused) {
                input_handler.rumble (
                    player, strong_magnitude, weak_magnitude, milliseconds
                );
            }
        });

        proxy.current_media_changed.connect (media => {
            last_current_media = current_media = media;
        });

        proxy.power_off.connect (() => {
            power_off ();
        });

        proxy.performance_report.connect ((actual_fps, target_fps) => {
            performance = new PerformanceInfo (actual_fps, target_fps);
        });

        last_current_media = current_media = yield proxy.get_current_media ();

        notify["current-media"].connect (() => {
            if (last_current_media == current_media)
                return;

            last_current_media = current_media;

            if (unlikely (proxy == null))
                return;

            proxy.set_current_media.begin (current_media);
        });

        for (int i = 0; i < video_buffers.length; i++) {
            video_buffers[i].lock ();
            bool empty = video_buffers[i].is_empty ();
            video_buffers[i].unlock ();

            if (!empty) {
                handle_redraw (i);
                break;
            }
        }
    }

    private async void change_render_mode (bool is_dmabuf) {
        changing_render_mode = true;

        if (!is_dmabuf) {
            dmabufs = null;
            changing_render_mode = false;
            dmabuf_changed ();
            return;
        }

        dmabufs = {};

        try {
            for (int i = 0; i < video_buffers.length; i++) {
                Variant metadata;
                int fd = FdUtils.unwrap (yield proxy.get_dmabuf (i, out metadata));

                dmabufs += new Dmabuf (fd, metadata);
            }
        } catch (Error e) {
            critical ("Failed to change video mode: %s", e.message); // TODO
        }

        changing_render_mode = false;

        dmabuf_changed ();
    }

    private void push_frame (Frame new_frame) {
        for (int i = frames.length - 1; i > 0; i--)
            frames[i] = frames[i - 1];

        frames[0] = new_frame;
    }

    private void handle_redraw (int which) {
        redraw_idle_ids[which] = 0;

        // We don't want to redraw the game while loading the state, except the
        // initial load where we want to get a frame asap
        if ((loading_state != null && !loading) || changing_render_mode)
            return;

        var video_buffer = video_buffers[which];

        video_buffer.lock ();

        int new_frame_number = video_buffer.get_frame_number ();
        if (unlikely (new_frame_number == frame_number)) {
            video_buffer.unlock ();
            return;
        }

        frame_number = new_frame_number;

        var region = video_buffer.get_region ();
        double aspect_ratio = video_buffer.get_aspect_ratio ();
        bool flipped = video_buffer.get_flipped ();
        var interlacing = video_buffer.get_interlacing_mode ();
        var overscan = video_buffer.get_overscan ();
        var colorburst = video_buffer.get_colorburst ();
        double audio_level = video_buffer.get_audio_level ();

        if (dmabufs != null) {
            video_buffer.unlock ();

            push_frame (new Frame (
                null, which, new_frame_number, region, aspect_ratio, flipped,
                interlacing, overscan, colorburst, audio_level
            ));

            redraw ();

            return;
        }

        var area = video_buffer.get_area ();
        uint row_stride = video_buffer.get_row_stride ();
        int local_offset = video_buffer.get_offset ();
        var format = video_buffer.get_pixel_format ();
        var pixels = video_buffer.get_pixels ();

        int pixel_size = format.get_pixel_size ();
        size_t offset = area.y * row_stride + area.x * pixel_size + local_offset;
        size_t size = row_stride * area.height;

        var bytes = create_bytes (pixels + offset, size);
        video_buffer.unlock ();

        Gdk.MemoryFormat gdk_format;

        switch (format) {
            case R8G8B8:
                gdk_format = R8G8B8;
                break;
            case R8G8B8X8:
                gdk_format = R8G8B8X8;
                break;
            case B8G8R8X8:
                gdk_format = B8G8R8X8;
                break;
            default:
                assert_not_reached ();
        }

        var texture = new Gdk.MemoryTexture (
            (int) area.width,
            (int) area.height,
            gdk_format,
            bytes,
            row_stride
        );

        push_frame (new Frame (
            texture, -1, new_frame_number, region, aspect_ratio, flipped,
            interlacing, overscan, colorburst, audio_level
        ));

        redraw ();
    }

    private async File create_save_location () throws Error {
        var tmp_dir = yield File.new_tmp_dir_async ("highscore_save_XXXXXX");

        return tmp_dir.get_child ("save");
    }

    public async void start () throws Error requires (!running) {
        yield start_process ();

        used_firmware = {};

        var manager = FirmwareManager.get_instance ();
        var list = manager.list_firmware_for_platform (platform);
        if (list != null) {
            foreach (var f in list.list_firmware ()) {
                var file = f.get_file ();

                var requirement = core.get_firmware_requirement (
                    f.platform, f.id
                );

                if (requirement == UNUSED)
                    continue;

                if (requirement == OPTIONAL && initial_snapshot != null && load_on_startup) {
                    var version = initial_snapshot.firmware[f.nick];

                    // Other cases are fine since snapshots won't be compatible
                    // anyway. The only problematic case is "we have the
                    // firmware but the snapshot doesn't use it"
                    if (version == null) {
                        UsedFirmware data = { f, null };
                        used_firmware += data;
                        continue;
                    }
                }

                if (file.query_exists ())
                    yield proxy.set_firmware_path (f.id, file.peek_path ());

                UsedFirmware data = { f, f.get_current_version () };
                used_firmware += data;
            }
        }

        yield delegate.before_load ();

        save_location = yield create_save_location ();

        if (likely (initial_snapshot != null))
            yield initial_snapshot.load_data (save_location);

        string[] rom_paths = {};
        foreach (var media in game.get_media ())
            rom_paths += media.file.get_path ();

        yield proxy.load_rom (rom_paths, save_location.get_path ());

        input_handler.freeze_controller_notify ();

        for (uint i = 0; i < get_max_players (); i++)
            input_handler.reset_controller (i);

        media_length = yield proxy.get_media_length ();

        yield delegate.after_load ();

        input_handler.thaw_controller_notify ();

        yield proxy.start ();

        input_handler.start ();

        loading_state = null;
        loading = false;

        for (uint i = 0; i < get_n_players (); i++)
            controls_enabled_changed (i);

        game.start_playing ();
    }

    public async void stop () throws Error {
        if (unlikely (!running))
            return;

        input_handler.stop_rumble ();

        game.stop_playing ();

        yield process.stop ();
        proxy = null;
        stopped (null);

        dmabufs = null;

        if (save_location != null) {
            yield FileUtils.delete_recursively (save_location.get_parent ());
            save_location = null;
        }
    }

    public async void reset (bool hard) throws Error requires (running) {
        input_handler.stop_rumble ();

        game.update_played_time ();

        yield delegate.before_reset (hard);

        yield proxy.reset (hard);

        yield delegate.after_reset (hard);
    }

    public async void pause () throws Error requires (running) {
        if (wants_to_pause || resuming) {
            wants_to_pause = true;
            return;
        }

        if (paused)
            return;

        pausing = true;
        yield proxy.pause ();
        yield delegate.pause ();

        input_handler.stop_rumble ();

        game.stop_playing ();

        pausing = false;
        paused = true;

        if (wants_to_resume) {
            wants_to_resume = false;
            yield resume ();
        }
    }

    public async void resume () throws Error requires (running) {
        if (wants_to_resume || pausing) {
            wants_to_resume = true;
            return;
        }

        if (!paused)
            return;

        resuming = true;
        game.start_playing ();

        try {
            yield delegate.resume ();
            yield proxy.resume ();
        } catch (Error e) {
            stopped (e.message);
        }

        resuming = false;
        paused = false;

        if (wants_to_pause) {
            wants_to_pause = false;
            yield pause ();
        }
    }

    public async bool load_snapshot (
        Snapshot snapshot,
        bool reload_data
    ) throws Error requires (running) {
        if (!snapshot.is_valid () || !snapshot.has_state ())
            return false;

        try {
            loading_state = snapshot;

            loading_snapshot (snapshot);

            if (reload_data) {
                var old_save_location = save_location;

                save_location = yield create_save_location ();

                yield snapshot.load_data (save_location);
                yield proxy.reload_save (save_location.get_path ());

                yield FileUtils.delete_recursively (
                    old_save_location.get_parent ()
                );
            }

            yield delegate.before_load_state (snapshot.platform_metadata);

            var savestate_path = snapshot.get_savestate_path ();
            yield proxy.set_state_colorburst (snapshot.get_colorburst ());
            yield proxy.load_state (savestate_path);
            yield proxy.reset_state_colorburst ();

            yield delegate.after_load_state (snapshot.platform_metadata);

            used_firmware = {};

            var manager = FirmwareManager.get_instance ();
            var list = manager.list_firmware_for_platform (platform);
            if (list != null) {
                foreach (var f in list.list_firmware ()) {
                    UsedFirmware data;

                    if (f.nick in snapshot.firmware) {
                        data = { f, snapshot.firmware[f.nick] };
                    } else {
                        var requirement = core.get_firmware_requirement (
                            f.platform, f.id
                        );

                        if (requirement == REQUIRED)
                            data = { f, f.get_current_version () };
                        else
                            data = { f, null };
                    }

                    used_firmware += data;
                }
            }
        } finally {
            loading_state = null;

            for (uint i = 0; i < get_n_players (); i++)
                controls_enabled_changed (i);
        }

        input_handler.stop_rumble ();

        debug (
           "Loaded snapshot %s (%s)",
           snapshot.dir.get_basename (), snapshot.name
        );

        return true;
    }

    private Frame? get_static_frame (ScreenshotProvider provider, int which) {
        if (frames == null || which >= frames.length)
            return null;

        var source = frames[which];
        if (source.texture != null)
            return source;

        var texture = provider.get_raw_texture (which);
        if (unlikely (texture == null))
            return null;

        return source.replace_texture (texture, true);
    }

    public async void save_into_snapshot (
        Snapshot snapshot,
        string? name,
        SaveReason reason,
        ScreenshotProvider provider
    ) throws Error requires (running || !reason.needs_state ()) {
        // Save
        if (likely (running))
            yield proxy.sync_save ();
        yield snapshot.save_data (save_location);

        Frame? frame = null;

        // Don't save state on power off, just the save data
        if (reason.needs_state ()) {
            // Savestate
            var savestate_path = snapshot.get_savestate_path ();
            yield proxy.save_state (savestate_path);

            // Frame
            frame = get_static_frame (provider, 0);
        }

        // Metadata
        Snapshot.ControllerData[] controllers = {};
        for (uint i = 0; i < get_max_players (); i++) {
            Snapshot.ControllerData data = {};

            var controller = get_controller (i);

            if (controller != null) {
                data.id = controller.id;
                data.disabled_controls = controller.get_disabled_controls ();
            } else {
                data.id = null;
                data.disabled_controls = {};
            }

            controllers += data;
        }

        var platform_metadata = platform.create_snapshot_metadata ();
        if (platform_metadata != null)
            yield delegate.save_state (platform_metadata);

        var firmware = yield get_used_firmware ();

        yield snapshot.save_metadata (
            new DateTime.now (),
            platform,
            core,
            name,
            reason,
            controllers,
            firmware,
            frame,
            platform_metadata
        );

        game.update_played_time ();
    }

    public async UsedFirmware[] get_used_firmware () throws Error {
        UsedFirmware[] ret = {};

        foreach (var firmware in used_firmware) {
            if (yield proxy.get_firmware_used (firmware.firmware.id))
                ret += firmware;
        }

        return ret;
    }

    public Controller? get_controller (uint player) {
        return input_handler.get_controller (player);
    }

    public void set_controller (uint player, string? id) {
        input_handler.set_controller (player, id);
    }

    public bool get_control_enabled (uint player, string control) {
        if (loading_state != null) {
            if (get_controller (player).get_control (control) == null)
                return false;

            var disabled_controls = loading_state.get_disabled_controls (player);

            return !(control in disabled_controls);
        }

        return input_handler.get_control_enabled (player, control);
    }

    public void set_control_enabled (uint player, string control, bool enabled) {
        input_handler.set_control_enabled (player, control, enabled);

        controls_enabled_changed (player);
    }

    public bool key_pressed (Keyboard.Key key) {
        if (likely (running))
            return input_handler.key_pressed (key);

        return false;
    }

    public void key_released (Keyboard.Key key) {
        if (likely (running))
            input_handler.key_released (key);
    }

    public void focus_leave () {
        if (likely (running))
            input_handler.focus_leave ();
    }

    public bool drag_begin (int screen_id, double x, double y) {
        if (likely (running))
            return input_handler.drag_begin (screen_id, x, y);

        return false;
    }

    public void drag_update (double x, double y) {
        if (likely (running))
            input_handler.drag_update (x, y);
    }

    public void drag_end () {
        if (likely (running))
            input_handler.drag_end ();
    }

    public void touch_button_pressed (string element) {
        if (likely (running))
            input_handler.touch_button_pressed (element);
    }

    public void touch_button_released (string element) {
        if (likely (running))
            input_handler.touch_button_released (element);
    }

    public void touch_stick_moved (string element, double x, double y) {
        if (likely (running))
            input_handler.touch_stick_moved (element, x, y);
    }

    public void clear_touch_controls () {
        if (unlikely (input_handler == null))
            return;

        input_handler.clear_touch_controls ();
    }

    public Gtk.Widget? create_header_widget (FullscreenView view) {
        return delegate.create_header_widget (view);
    }

    public void secondary_view_closed () {
        delegate.secondary_view_closed ();
    }

    public CursorType get_cursor (Screen screen) {
        int index = -1;

        for (int i = 0; i < screens.length; i++) {
            if (screens[i].id == screen.id) {
                index = i;
                break;
            }
        }

        return screen_cursors[index];
    }

    public void set_rumble_enabled (uint player, bool enabled) {
        input_handler.set_rumble_enabled (player, enabled);
    }

    public void get_rumble_indicator (int i, out double strong_magnitude, out double weak_magnitude) {
        input_handler.get_rumble_indicator (i, out strong_magnitude, out weak_magnitude);
    }

    public uint get_n_players () {
        return delegate.get_n_players ();
    }

    public uint get_max_players () {
        return input_handler.get_max_players ();
    }

    private void update_speed () {
        double speed = 1;

        if (fast_forward)
            speed *= fast_forward_speed;
        else if (slow_motion)
            speed *= slow_motion_speed;

        proxy.set_speed_factor.begin (speed);
    }

    public Frame?[] get_frames () {
        if (unlikely (frames == null))
            return {};

        return frames;
    }

    public Dmabuf[]? get_dmabufs () {
        return dmabufs;
    }

    public void placeholder_activated () {
        delegate.placeholder_activated ();
    }
}
