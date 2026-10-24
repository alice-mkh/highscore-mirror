// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
public class Highscore.RunnerServer : Object {
    public signal void redraw (int which);
    public signal void render_mode_changed (bool dmabuf);
    public signal void rumble (uint player, double strong_magnitude, double weak_magnitude, uint16 milliseconds);
    public signal void current_media_changed (uint media);
    public signal void power_off ();
    public signal void performance_report (double fps, double target_fps);
    [DBus (visible = false)]
    public signal void stopped ();

    private Runner runner;
    private SharedVideoBuffer[] video_buffers;
    private SharedInputBuffer input_buffer;
    private Dmabuf[]? dmabufs;

    private CoreModule module;
    private GenericSet<Hs.Platform> registered_platforms;


    public RunnerServer (string game_title, string core_filename, string platform_name) {
        var platform = Hs.Platform.get_from_name (platform_name);

        Hs.Core core = null;

        try {
            module = new CoreModule (core_filename);
            core = module.get_core (platform);
        } catch (Error e) {
            error ("Failed to load core: %s", e.message);
        }

        video_buffers = {};
        video_buffers += new SharedVideoBuffer ();
        video_buffers += new SharedVideoBuffer ();

        input_buffer = new SharedInputBuffer (platform);

        runner = new Runner (core, video_buffers, input_buffer, game_title);

        runner.redraw.connect (which => redraw (which));

        runner.set_dmabuf.connect (dmabufs => {
            this.dmabufs = dmabufs;
            render_mode_changed (dmabufs != null);
        });

        runner.rumble.connect ((player, strong_magnitude, weak_magnitude, milliseconds) => {
            rumble (player, strong_magnitude, weak_magnitude, milliseconds);
        });

        runner.power_off.connect (() => {
            power_off ();
        });

        runner.performance_report.connect ((actual_fps, target_fps) => {
            performance_report (actual_fps, target_fps);
        });

        runner.notify["current-media"].connect (() => {
            current_media_changed (runner.current_media);
        });

        registered_platforms = new GenericSet<Hs.Platform> (direct_hash, direct_equal);
    }

    private void register_recursive (Hs.Platform platform, DBusConnection connection) throws Error {
        if (platform in registered_platforms)
            return;

        register_platform_server (platform, connection);
        registered_platforms.add (platform);

        var base_platform = platform.get_base_platform ();
        if (base_platform != platform)
            register_recursive (base_platform, connection);

        base_platform = platform.get_secondary_base_platform ();
        if (base_platform != platform)
            register_recursive (base_platform, connection);
    }

    internal void register_platforms (DBusConnection connection) throws Error {
        register_recursive (runner.core.platform, connection);
    }

    private uint register_platform_server (Hs.Platform platform, DBusConnection connection) throws Error {
        var registry = PlatformRegistry.get_instance ();
        var p = registry.get_platform (platform);
        var name = platform.get_name ();

        return p.register_server (
            runner, connection, @"/app/drey/Highscore/Runner/$name"
        );
    }

    public async void load_rom (string[] rom_paths, string save_path) throws Error {
        runner.load_rom (rom_paths, save_path);
    }

    public async void start () throws Error {
        runner.start ();
    }

    public async UnixInputStream get_input_buffer () throws Error {
        return FdUtils.wrap (input_buffer);
    }

    public async int get_n_video_buffers () throws Error {
        return video_buffers.length;
    }

    public async UnixInputStream get_video_buffer (int i) throws Error {
        return FdUtils.wrap (video_buffers[i]);
    }

    public async UnixInputStream get_dmabuf (int i, out Variant metadata) throws Error {
        metadata = dmabufs[i].serialize_metadata ();

        return FdUtils.wrap (dmabufs[i]);
    }

    public async void stop () throws Error {
        runner.stop ();

        Idle.add_once (() => {
            stopped ();
        });
    }

    public async void reset (bool hard) throws Error {
        runner.reset (hard);
    }

    public async void pause () throws Error {
        runner.pause ();
    }

    public async void resume () throws Error {
        runner.resume ();
    }

    public async void reload_save (string path) throws Error {
        runner.reload_save (path);
    }

    public async void sync_save () throws Error {
        runner.sync_save ();
    }

    public async void save_state (string path) throws Error {
        yield runner.save_state (path);
    }

    public async void load_state (string path) throws Error {
        yield runner.load_state (path);
    }

    public async void set_state_colorburst (Colorburst colorburst) throws Error {
        runner.state_colorburst = colorburst;
    }

    public async void reset_state_colorburst () throws Error {
        runner.state_colorburst = null;
    }

    public async uint get_media_length () throws Error {
        return runner.get_media_length ();
    }

    public async uint get_current_media () throws Error {
        return runner.current_media;
    }

    public async void set_current_media (uint media) throws Error {
        runner.current_media = media;
    }

    public async void set_firmware_path (uint id, string path) throws Error {
        runner.set_firmware_path (id, path);
    }

    public async bool get_firmware_used (uint id) throws Error {
        return runner.get_firmware_used (id);
    }

    public async void set_settings (double volume, bool mute) throws Error {
        runner.set_settings (volume, mute);
    }

    public async void set_speed_factor (double speed_factor) throws Error {
        runner.set_speed_factor (speed_factor);
    }
}
