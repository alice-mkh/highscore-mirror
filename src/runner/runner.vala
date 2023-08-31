// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Runner : Object {
    private class Frontend : Object, Hs.Frontend {
        private weak Runner runner;

        public Frontend (Runner runner) {
            this.runner = runner;
        }

        public void play_samples (int16[] samples) {
            runner.player.add_samples (samples);
        }

        public Hs.SoftwareContext? create_software_context (uint width, uint height, Hs.PixelFormat format) {
            if (runner.renderer != null)
                return null;

            var renderer = new SoftwareRenderer (width, height, format);
            runner.renderer = renderer;
            return renderer;
        }

        public Hs.GLContext? create_gl_context (
            Hs.GLProfile profile,
            int major_version,
            int minor_version,
            Hs.GLFlags flags
        ) {
            if (runner.renderer != null)
                return null;

            var renderer = new OpenGLRenderer (profile, major_version, minor_version, flags);
            runner.renderer = renderer;
            return renderer;
        }

        public string get_cache_path () {
            return Path.build_filename (
                Environment.get_user_cache_dir (),
                "highscore",
                runner.core.name,
                null
            );
        }

        public void log (Hs.LogLevel level, string message) {
            LogLevelFlags flags;

            switch (level) {
                case DEBUG:
                    flags = LEVEL_DEBUG;
                    break;
                case INFO:
                    flags = LEVEL_INFO;
                    break;
                case MESSAGE:
                    flags = LEVEL_MESSAGE;
                    break;
                case WARNING:
                    flags = LEVEL_WARNING;
                    break;
                case CRITICAL:
                    flags = LEVEL_CRITICAL;
                    break;
                default:
                    assert_not_reached ();
            }

            log_structured (runner.core.name, flags, "MESSAGE", message);
        }
    }

    public enum CursorType {
        DEFAULT,
        CROSSHAIR,
    }

    public enum Rotation {
        0_DEG,
        90_DEG,
        180_DEG,
        270_DEG;

        public float get_angle () {
            return (int) this * 90;
        }
    }

    public signal void redraw ();
    public signal void rotated (bool animate);

    private Hs.Core _core;
    public Hs.Core core {
        get { return _core; }
    }

    public Game game { get; construct; }

    public bool running { get; private set; }
    public bool uses_pointer { get; set; }
    public CursorType cursor { get; set; default = DEFAULT; }
    public Rotation rotation { get; private set; default = 0_DEG; }

    public Gdk.Texture texture { get; private set; }
    public bool flipped { get; private set; }

    private uint main_loop;

    private Renderer? renderer;

    private PaPlayer player;
    private uint32 sample_rate;
    private uint8 channels;

    private Frontend frontend;
    private RunnerDelegate delegate;

    public Runner (Hs.Core core, Game game) {
        Object (game: game);

        _core = core;

        frontend = new Frontend (this);
        core.frontend = frontend;

        player = new PaPlayer ();

        delegate = create_delegate ();
    }

    ~Runner () {
        stop ();
    }

    private RunnerDelegate create_delegate () {
        var type = game.platform.runner_delegate_type;

        if (type == Type.NONE && game.platform.parent != null)
            type = game.platform.parent.runner_delegate_type;

        if (type == Type.NONE)
            type = typeof (RunnerDelegate);

        return Object.new (type, runner: this) as RunnerDelegate;
    }

    public void start () throws Error {
        assert (!running);

        player.start ();

        var save_location = get_save_location ();

        core.load_rom (game.file.get_path (), save_location.get_path ());

        delegate.start ();

        core.start ();

        channels = (uint8) core.get_channels ();
        sample_rate = (uint32) core.get_sample_rate ();
        player.setup (channels, sample_rate);

        var source = new FrameSource (core.get_frame_rate ());
        source.set_callback (run_frame);

        main_loop = source.attach ();

        running = true;
    }

    public void stop () {
        if (!running)
            return;

        core.stop ();

        if (main_loop > 0) {
            Source.remove (main_loop);
            main_loop = 0;
        }

        player.stop ();

        running = false;
    }

    public void reset () {
        delegate.before_reset ();

        core.reset ();

        delegate.after_reset ();
    }

    private bool run_frame () {
        if (main_loop == 0)
            return false;

        core.run_frame ();

        if (renderer != null) {
            texture = renderer.run_frame ();
            flipped = renderer.is_flipped ();

            redraw ();
        }

        uint8 channels = (uint8) core.get_channels ();
        uint32 sample_rate = (uint32) core.get_sample_rate ();

        if (channels != this.channels || sample_rate != this.sample_rate) {
            this.channels = channels;
            this.sample_rate = sample_rate;
            player.setup (channels, sample_rate);
        }

        return true;
    }

    public void pause () {
        if (!running || main_loop == 0)
            return;

        Source.remove (main_loop);
        main_loop = 0;

        core.pause ();

        delegate.pause ();
    }

    public void resume () {
        if (!running || main_loop > 0)
            return;

        delegate.resume ();

        var source = new FrameSource (core.get_frame_rate ());
        source.set_callback (run_frame);

        main_loop = source.attach ();

        core.resume ();
    }

    public File get_save_dir () {
        var data_dir = Environment.get_user_data_dir ();
        var save_dir_path = Path.build_filename (data_dir, "highscore", "saves");

        return File.new_for_path (save_dir_path);
    }

    private File get_save_location () throws Error {
        var save_dir = get_save_dir ();
        if (!save_dir.query_exists ())
            save_dir.make_directory_with_parents ();

        return save_dir.get_child (@"$(game.uid).save");
    }

    public async void save_state () throws Error {
        var save_dir = get_save_dir ();
        if (!save_dir.query_exists ())
            save_dir.make_directory_with_parents ();

        // Save
        core.save_data ();

        // Savestate
        var savestate_file = save_dir.get_child (@"$(game.uid).savestate");
        yield core.save_state (savestate_file.get_path (), null);

        // Screenshot
        var downloader = new Gdk.TextureDownloader (texture);
        downloader.set_format (R8G8B8);

        size_t rowstride;
        var bytes = downloader.download_bytes (out rowstride);

        var pixbuf = new Gdk.Pixbuf.from_data (
            bytes.get_data (),
            RGB,
            false,
            8,
            texture.get_width (),
            texture.get_height (),
            (int) rowstride
        );

        var screenshot_file = save_dir.get_child (@"$(game.uid).png");
        pixbuf.save (screenshot_file.get_path (), "png", null);

        // Metadata
        var metadata_file = save_dir.get_child (@"$(game.uid).metadata");
        if (metadata_file.query_exists ())
            metadata_file.@delete ();

        var keyfile = new KeyFile ();

        keyfile.set_string ("Metadata", "Creation Date", new DateTime.now ().to_string ());
        keyfile.set_string ("Metadata", "Platform", game.platform.prefix);
        keyfile.set_string ("Metadata", "Core", core.name);

        keyfile.set_boolean ("Screenshot", "Flipped", flipped);
        keyfile.set_double ("Screenshot", "Aspect Ratio", get_aspect_ratio ());

        delegate.save_state (keyfile);

        keyfile.save_to_file (metadata_file.get_path ());
    }

    public async bool load_state () throws Error {
        var save_dir = get_save_dir ();
        if (!save_dir.query_exists ())
            return false;

        var savestate_file = save_dir.get_child (@"$(game.uid).savestate");
        if (!savestate_file.query_exists ())
            return false;

        var metadata_file = save_dir.get_child (@"$(game.uid).metadata");
        if (!metadata_file.query_exists ())
            return false;

        // Savestate
        yield core.load_state (savestate_file.get_path (), null);

        // Metadata
        var keyfile = new KeyFile ();
        keyfile.load_from_file (metadata_file.get_path (), KeyFileFlags.NONE);

        delegate.load_state (keyfile);

        return true;
    }

    public void rotate (Rotation rotation, bool animate) {
        this.rotation = rotation;

        rotated (animate);
    }

    public double get_aspect_ratio () requires (running) {
        return core.get_aspect_ratio () * get_texture_width_multiplier () / get_texture_height_multiplier ();
    }

    public float get_texture_width_multiplier () {
        return delegate.get_texture_width_multiplier ();
    }

    public float get_texture_height_multiplier () {
        return delegate.get_texture_height_multiplier ();
    }

    public void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        delegate.gamepad_button_pressed (gamepad, button);
    }

    public void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        delegate.gamepad_button_released (gamepad, button);
    }

    public void gamepad_analog_moved (Gamepad gamepad, Gamepad.Analog analog, double x, double y) {
        delegate.gamepad_analog_moved (gamepad, analog, x, y);
    }

    public bool key_pressed (int keycode) {
        return delegate.key_pressed (keycode);
    }

    public void key_released (int keycode) {
        delegate.key_released (keycode);
    }

    public bool drag_begin (double x, double y) {
        return delegate.drag_begin (x, y);
    }

    public void drag_update (double x, double y) {
        delegate.drag_update (x, y);
    }

    public void drag_end (double x, double y) {
        delegate.drag_end (x, y);
    }

    public void snapshot_frame (
        Gtk.Snapshot snapshot,
        Gdk.Texture texture,
        Gsk.ScalingFilter filter,
        Graphene.Rect rect
    ) {
        delegate.snapshot_frame (snapshot, texture, filter, rect);
    }

    public Gtk.Widget? get_header_widget () {
        return delegate.get_header_widget ();
    }
}
