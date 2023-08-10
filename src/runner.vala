// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Runner : Object {
    public signal void redraw ();

    private Hs.Core _core;
    public Hs.Core core {
        get { return _core; }
    }

    public Hs.Platform platform { get; construct; }

    public bool running { get; private set; }
    public bool uses_pointer { get; private set; }
    public Gdk.Cursor? cursor { get; private set; }

    private File rom;
    private uint main_loop;

    private uint width;
    private uint height;
    private Hs.PixelFormat format;
    private PaPlayer player;
    private RunnerDelegate delegate;

    private uint8[] frame_buffer;

    public Runner (Hs.Core core, Hs.Platform platform) {
        Object (platform: platform);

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

        uses_pointer = delegate.uses_pointer;
        delegate.notify["uses-pointer"].connect (() => {
            uses_pointer = delegate.uses_pointer;
        });

        cursor = delegate.cursor;
        delegate.notify["cursor"].connect (() => {
            cursor = delegate.cursor;
        });

        setup_platform ();
    }

    ~Runner () {
        stop ();
    }

    private RunnerDelegate create_delegate () {
        var platform_object = PlatformRegister.get_register ().get_platform (platform);
        var type = platform_object.runner_delegate_type;

        if (type == Type.NONE) {
            platform_object = PlatformRegister.get_register ().get_platform (
                platform.get_base_platform ()
            );

            type = platform_object.runner_delegate_type;
        }

        if (type == Type.NONE)
            type = typeof (RunnerDelegate);

        return Object.new (type, runner: this) as RunnerDelegate;
    }

    public void setup_platform () {
        if (core.platform == FAMICOM_DISK_SYSTEM) {
            var fds_core = core as Hs.FdsCore;

            fds_core.get_fds_bios_path.connect (() => {
                var data_dir = Environment.get_user_data_dir ();
                var bios_path = Path.build_filename (data_dir, "highscore", "bios", "disksys.rom");
                var bios_file = File.new_for_path (bios_path);

                if (bios_file.query_exists ())
                    return bios_file.get_path ();

                return "";
            });
        }
    }

    public void start (File rom) {
        assert (!running);

        this.rom = rom;

        try {
            var save_location = get_save_location ();

            core.start (rom.get_path (), save_location.get_path ());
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
        core.reset ();
    }

    private bool run_frame () {
        if (main_loop == 0)
            return false;

        core.run_frame ();
        player.run_frame ();

        redraw ();

        return true;
    }

    private File get_savestate_file () throws Error {
        var data_dir = Environment.get_user_data_dir ();
        var save_dir_path = Path.build_filename (data_dir, "highscore", "saves");
        var save_dir_file = File.new_for_path (save_dir_path);

        if (!save_dir_file.query_exists ())
            save_dir_file.make_directory_with_parents ();

        string platform_str = core.platform.get_prefix ();

        var save_filename = Fingerprint.get_uid (rom, platform_str);
        save_filename = @"$save_filename.savestate";

        return save_dir_file.get_child (save_filename);
    }

    private File get_screenshot_file () throws Error {
        var data_dir = Environment.get_user_data_dir ();
        var save_dir_path = Path.build_filename (data_dir, "highscore", "saves");
        var save_dir_file = File.new_for_path (save_dir_path);

        if (!save_dir_file.query_exists ())
            save_dir_file.make_directory_with_parents ();

        string platform_str = core.platform.get_prefix ();

        var save_filename = Fingerprint.get_uid (rom, platform_str);
        save_filename = @"$save_filename.png";

        return save_dir_file.get_child (save_filename);
    }

    private File get_save_location () throws Error {
        var data_dir = Environment.get_user_data_dir ();
        var save_dir_path = Path.build_filename (data_dir, "highscore", "saves");
        var save_dir_file = File.new_for_path (save_dir_path);

        if (!save_dir_file.query_exists ())
            save_dir_file.make_directory_with_parents ();

        string platform_str = core.platform.get_prefix ();

        var save_filename = Fingerprint.get_uid (rom, platform_str);
        save_filename = @"$save_filename.save";

        return save_dir_file.get_child (save_filename);
    }

    public void save_data () {
        try {
            core.save_data ();
        } catch (Error e) {
            warning ("Couldn't save data: %s", e.message);
        }
    }

    public void save_state () {
        try {
            var save_file = get_savestate_file ();

            core.save_state (save_file.get_path ());
        } catch (Error e) {
            warning ("Couldn't save state: %s", e.message);
        }
    }

    public void save_screenshot () {
        try {
            var save_file = get_screenshot_file ();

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

            pixbuf.save (save_file.get_path (), "png", null);
        } catch (Error e) {
            warning ("Couldn't save screenshot: %s", e.message);
        }
    }

    public void load_state () {
        try {
            var save_file = get_savestate_file ();
            if (!save_file.query_exists ())
                return;

            core.load_state (save_file.get_path ());
        } catch (Error e) {
            warning ("Couldn't save state: %s", e.message);
        }
    }

    public Gdk.Texture get_texture () {
        Hs.Rectangle screen_rect = {};
        size_t rowstride = core.get_row_stride ();

        if (!core.get_screen_rect (out screen_rect))
            screen_rect.init (0, 0, (int) width, (int) height);

        var bytes = new Bytes (frame_buffer);

        if (screen_rect.x != 0 || screen_rect.y != 0  ||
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
        int button = delegate.map_key_to_button (keycode);

        if (button >= 0) {
            core.button_pressed (1, button);
            return Gdk.EVENT_STOP;
        }

        return Gdk.EVENT_PROPAGATE;
    }

    public void key_released (int keycode) {
        int button = delegate.map_key_to_button (keycode);

        if (button >= 0)
            core.button_released (1, button);
    }
}
