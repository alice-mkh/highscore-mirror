// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Runner : Object {
    public enum CursorType {
        DEFAULT,
        CROSSHAIR,
    }

    public signal void redraw ();

    private Hs.Core _core;
    public Hs.Core core {
        get { return _core; }
    }

    public Game game { get; construct; }

    public bool running { get; private set; }
    public bool uses_pointer { get; set; }
    public CursorType cursor { get; set; default = DEFAULT; }

    private uint main_loop;

    private uint width;
    private uint height;
    private Hs.PixelFormat format;
    private PaPlayer player;
    private RunnerDelegate delegate;

    private uint8[] frame_buffer;

    public Runner (Hs.Core core, Game game) {
        Object (game: game);

        _core = core;

        core.request_framebuffer.connect ((width, height, format) => {
            this.width = width;
            this.height = height;
            this.format = format;

            frame_buffer = new uint8[height * width * format.get_pixel_size ()];

            return frame_buffer;
        });

        player = new PaPlayer ();
        core.play_samples.connect (player.add_samples);

        delegate = create_delegate ();
        delegate.setup ();
    }

    ~Runner () {
        stop ();
    }

    private RunnerDelegate create_delegate () {
        var platform_object = game.platform;
        var type = platform_object.runner_delegate_type;

        if (type == Type.NONE) {
            platform_object = PlatformRegister.get_register ().get_platform (
                platform_object.platform.get_base_platform ()
            );

            type = platform_object.runner_delegate_type;
        }

        if (type == Type.NONE)
            type = typeof (RunnerDelegate);

        return Object.new (type, runner: this) as RunnerDelegate;
    }

    public void start () {
        assert (!running);

        try {
            var save_location = get_save_location ();

            core.start (game.file.get_path (), save_location.get_path ());
        } catch (Error e) {
            critical ("Error starting core: %s", e.message);
            _core = null;
            return;
        }

        player.setup (
            (uint8) core.get_channels (),
            (uint32) core.get_sample_rate ()
        );

        delegate.start ();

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
        player.run_frame ();

        redraw ();

        return true;
    }

    public void pause () {
        if (!running || main_loop == 0)
            return;

        Source.remove (main_loop);
        main_loop = 0;

        delegate.pause ();
    }

    public void resume () {
        if (!running || main_loop > 0)
            return;

        delegate.resume ();

        var source = new FrameSource (core.get_frame_rate ());
        source.set_callback (run_frame);

        main_loop = source.attach ();
    }

    public File get_save_dir () {
        var data_dir = Environment.get_user_data_dir ();
        var save_dir_path = Path.build_filename (data_dir, "highscore", "saves");
        var save_dir_file = File.new_for_path (save_dir_path);

        return save_dir_file;
    }

    private File get_save_location () throws Error {
        var save_dir = get_save_dir ();
        if (!save_dir.query_exists ())
            save_dir.make_directory_with_parents ();

        return save_dir.get_child (@"$(game.uid).save");
    }

    public void save_state () {
        try {
            var save_dir = get_save_dir ();
            if (!save_dir.query_exists ())
                save_dir.make_directory_with_parents ();

            // Save
            core.save_data ();

            // Savestate
            var savestate_file = save_dir.get_child (@"$(game.uid).savestate");
            core.save_state (savestate_file.get_path ());

            // Screenshot
            var texture = get_texture ();
            var downloader = new Gdk.TextureDownloader (texture);
            downloader.set_format (R8G8B8);

            size_t stride;
            var bytes = downloader.download_bytes (out stride);

            var pixbuf = new Gdk.Pixbuf.from_data (
                bytes.get_data (),
                RGB,
                false,
                8,
                texture.get_width (),
                texture.get_height (),
                (int) stride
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
//            keyfile.set_string ("Metadata", "Core", core.name);

            keyfile.set_double ("Screenshot", "Aspect Ratio", get_aspect_ratio ());

            delegate.save_state (keyfile);

            keyfile.save_to_file (metadata_file.get_path ());
        } catch (Error e) {
            warning ("Couldn't save screenshot: %s", e.message);
        }
    }

    public bool load_state () {
        try {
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
            core.load_state (savestate_file.get_path ());

            // Metadata
            var keyfile = new KeyFile ();
            keyfile.load_from_file (metadata_file.get_path (), KeyFileFlags.NONE);

            delegate.load_state (keyfile);

            return true;
        } catch (Error e) {
            warning ("Couldn't load state: %s", e.message);

            return false;
        }
    }

    public Gdk.Texture get_texture () {
        Hs.Rectangle screen_rect = {};
        size_t rowstride = core.get_row_stride ();

        if (!core.get_screen_rect (out screen_rect))
            screen_rect.init (0, 0, (int) width, (int) height);

        var bytes = new Bytes (frame_buffer);

        if (screen_rect.x != 0 || screen_rect.y != 0 ||
            screen_rect.width != width || screen_rect.height != height) {
            int pixel_size = format.get_pixel_size ();
            size_t offset = screen_rect.y * rowstride + screen_rect.x * pixel_size;
            size_t size = rowstride * (screen_rect.height - 1) + screen_rect.width * pixel_size;
            bytes = new Bytes.from_bytes (bytes, offset, size);
        }

        Gdk.MemoryFormat gdk_format;

        switch (format) {
            case RGB888:
                gdk_format = R8G8B8;
                break;
            case XRGB8888:
                gdk_format = R8G8B8A8_PREMULTIPLIED;
                break;
            case XRGB8888_REV:
                gdk_format = B8G8R8A8_PREMULTIPLIED;
                break;
            default:
                assert_not_reached ();
        }

        return new Gdk.MemoryTexture (
            screen_rect.width,
            screen_rect.height,
            gdk_format,
            bytes,
            rowstride
        );
    }

    public double get_aspect_ratio () {
        return core.get_aspect_ratio ();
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

    public bool key_pressed (int keycode) {
        return delegate.key_pressed (keycode);
    }

    public void key_released (int keycode) {
        delegate.key_released (keycode);
    }

    public Gtk.Widget? get_header_widget () {
        return delegate.get_header_widget ();
    }
}
