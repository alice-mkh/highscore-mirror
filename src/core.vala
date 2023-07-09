// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Core : Gtk.Widget {
    public signal void redraw ();

    public Hs.Platform platform {
        get { return core.platform; }
    }

    private File rom;
    private Hs.Core core;
    private uint main_loop;

    private uint width;
    private uint height;
    private uint rowstride;
    private Hs.PixelFormat format;
    private PaPlayer player;

    private uint8[] frame_buffer;

    public Core (string core_name, Hs.Platform platform) {
        try {
            var register = CoreRegister.get_register ();
            var registrar = register.get_core_registrar (core_name);

            core = registrar.get_core (platform);
        } catch (Error e) {
            error ("Couldn't get core: %s", e.message);
        }

        core.request_framebuffer.connect ((width, height, rowstride, format) => {
            this.width = width;
            this.height = height;
            this.rowstride = rowstride;
            this.format = format;

            frame_buffer = new uint8[height * rowstride];

            return frame_buffer;
        });

        player = new PaPlayer ();
        core.play_samples.connect (player.add_samples);
    }

    ~Core () {
        stop ();
    }

    static construct {
        set_layout_manager_type (typeof (Gtk.BinLayout));
        set_css_name ("core-view");
    }

    public void load_rom (File rom) {
        var data_dir = Environment.get_user_data_dir ();
        var save_dir_path = Path.build_filename (data_dir, "highscore", "saves");
        var save_file_path = "";

        this.rom = rom;

        try {
            var save_dir_file = File.new_for_path (save_dir_path);

            if (!save_dir_file.query_exists ())
                save_dir_file.make_directory_with_parents ();

            string platform_str = core.platform.get_prefix ();

            var save_filename = Fingerprint.get_uid (rom, platform_str);
            save_filename = @"$save_filename.sav";
            var save_file = save_dir_file.get_child (save_filename);
            save_file_path = save_file.get_path ();
        } catch (Error e) {
            critical ("Cannot create save directory: %s", e.message);
        }

        try {
            core.load_rom (rom.get_path ());
        } catch (Error e) {
            assert_not_reached ();
        }

        core.set_save_location (save_file_path);
    }

    public void start () {
        player.sample_rate = core.get_sample_rate ();

        var source = new FrameSource (core.get_frame_rate ());
        source.set_callback (run_frame);

        main_loop = source.attach ();
    }

    public void stop () {
        core.reset ();

        if (main_loop > 0) {
            Source.remove (main_loop);
            main_loop = 0;
        }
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
        var save_dir_path = Path.build_filename (data_dir, "highscore", "savestates");
        var save_dir_file = File.new_for_path (save_dir_path);

        if (!save_dir_file.query_exists ())
            save_dir_file.make_directory_with_parents ();

        string platform_str = core.platform.get_prefix ();

        var save_filename = Fingerprint.get_uid (rom, platform_str);
        save_filename = @"$save_filename.savestate";

        return save_dir_file.get_child (save_filename);
    }

    public void save_state () {
        try {
            var save_file = get_savestate_file ();

            core.save_state (save_file.get_path ());
        } catch (Error e) {
            warning ("Couldn't save state: %s", e.message);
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

    public void button_pressed (int player, int button) {
        core.button_pressed (player, button);
    }

    public void button_released (int player, int button) {
        core.button_released (player, button);
    }

    public Gdk.Texture get_texture () {
        Hs.Rectangle screen_rect = {};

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

        return new Gdk.MemoryTexture (
            screen_rect.width,
            screen_rect.height,
            R8G8B8A8_PREMULTIPLIED,
            bytes,
            rowstride
        );
    }

    public double get_aspect_ratio () {
        return core.get_aspect_ratio ();
    }
}
