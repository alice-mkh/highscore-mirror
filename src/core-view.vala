// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.CoreView : Gtk.Widget {
    private File rom;
    private Hs.Core core;
    private uint main_loop;

    private uint width;
    private uint height;
    private uint rowstride;
    private Hs.PixelFormat format;
    private PaPlayer player;

    private uint8[] frame_buffer;

    public CoreView (string core_name, Hs.Platform platform) {
        focusable = true;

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

        var controller = new Gtk.EventControllerKey ();
        controller.key_pressed.connect ((keyval, keycode, state) => {
            keyval = Gdk.keyval_to_lower (keyval);

            int button = map_button (keyval);

            if (button >= 0) {
                core.button_pressed (1, button);
                return Gdk.EVENT_STOP;
            }

            return Gdk.EVENT_PROPAGATE;
        });
        controller.key_released.connect ((keyval, keycode, state) => {
            keyval = Gdk.keyval_to_lower (keyval);

            int button = map_button (keyval);

            if (button >= 0)
                core.button_released (1, button);
        });
        add_controller (controller);
    }

    ~CoreView () {
        stop ();
    }

    private int map_button (uint keyval) {
        if (core.platform == GB || core.platform == GBC) {
            switch (keyval) {
            case Gdk.Key.Up:
                return Hs.GBButton.UP;
            case Gdk.Key.Down:
                return Hs.GBButton.DOWN;
            case Gdk.Key.Left:
                return Hs.GBButton.LEFT;
            case Gdk.Key.Right:
                return Hs.GBButton.RIGHT;
            case Gdk.Key.d:
                return Hs.GBButton.A;
            case Gdk.Key.s:
                return Hs.GBButton.B;
            case Gdk.Key.Return:
                return Hs.GBButton.START;
            case Gdk.Key.BackSpace:
                return Hs.GBButton.SELECT;
            }
        }

        if (core.platform == GBA) {
            switch (keyval) {
            case Gdk.Key.Up:
                return Hs.GBAButton.UP;
            case Gdk.Key.Down:
                return Hs.GBAButton.DOWN;
            case Gdk.Key.Left:
                return Hs.GBAButton.LEFT;
            case Gdk.Key.Right:
                return Hs.GBAButton.RIGHT;
            case Gdk.Key.d:
                return Hs.GBAButton.A;
            case Gdk.Key.s:
                return Hs.GBAButton.B;
            case Gdk.Key.q:
                return Hs.GBAButton.L;
            case Gdk.Key.e:
                return Hs.GBAButton.R;
            case Gdk.Key.Return:
                return Hs.GBAButton.START;
            case Gdk.Key.BackSpace:
                return Hs.GBAButton.SELECT;
            }
        }

        return -1;
    }

    static construct {
        set_layout_manager_type (typeof (Gtk.BinLayout));
        set_css_name ("core-view");
    }

    private Gdk.Texture get_texture () {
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

    protected override void snapshot (Gtk.Snapshot snapshot) {
        if (frame_buffer == null)
            return;

        double aspect_ratio = core.get_aspect_ratio ();
        var texture = get_texture ();

        int widget_width = get_width ();
        int widget_height = get_height ();
        double widget_aspect_ratio = widget_width / (double) widget_height;

        Graphene.Rect rect = {};

        if (widget_aspect_ratio > aspect_ratio) {
            rect.size.width = widget_height * (float) aspect_ratio;
            rect.origin.x = (widget_width - rect.size.width) / 2;
            rect.origin.y = 0;
            rect.size.height = widget_height;
        } else {
            rect.size.height = widget_width / (float) aspect_ratio;
            rect.origin.x = 0;
            rect.origin.y = (widget_height - rect.size.height) / 2;
            rect.size.width = widget_width;
        }

        if (widget_width < width || widget_height < height)
            snapshot.append_scaled_texture (texture, TRILINEAR, rect);
        else
            snapshot.append_scaled_texture (texture, NEAREST, rect);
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

            string platform_str;
            switch (core.platform) {
                case GB:
                    platform_str = "gb";
                    break;
                case GBC:
                    platform_str = "gbc";
                    break;
                case GBA:
                    platform_str = "gba";
                    break;
                default:
                    assert_not_reached ();
            }

            var save_filename = Fingerprint.get_uid (rom, platform_str);
            var save_file = save_dir_file.get_child (save_filename);
            save_file_path = save_file.get_path ();
            save_file_path = @"$save_file_path.sav";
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

        queue_draw ();

        return true;
    }

    public void save_state () {
        var data_dir = Environment.get_user_data_dir ();
        var save_dir_path = Path.build_filename (data_dir, "highscore", "savestates");
        var save_file_path = "";

        try {
            var save_dir_file = File.new_for_path (save_dir_path);

            if (!save_dir_file.query_exists ())
                save_dir_file.make_directory_with_parents ();

            string platform_str;
            switch (core.platform) {
                case GB:
                    platform_str = "gb";
                    break;
                case GBC:
                    platform_str = "gbc";
                    break;
                case GBA:
                    platform_str = "gba";
                    break;
                default:
                    assert_not_reached ();
            }

            var save_filename = Fingerprint.get_uid (rom, platform_str);
            save_filename = @"$save_filename.savestate";

            var save_file = save_dir_file.get_child (save_filename);
            save_file_path = save_file.get_path ();

            core.save_state (save_file_path);
        } catch (Error e) {
            warning ("Couldn't save state: %s", e.message);
        }
    }

    public void load_state () {
        var data_dir = Environment.get_user_data_dir ();
        var save_dir_path = Path.build_filename (data_dir, "highscore", "savestates");
        var save_file_path = "";

        try {
            var save_dir_file = File.new_for_path (save_dir_path);

            if (!save_dir_file.query_exists ())
                save_dir_file.make_directory_with_parents ();

            string platform_str;
            switch (core.platform) {
                case GB:
                    platform_str = "gb";
                    break;
                case GBC:
                    platform_str = "gbc";
                    break;
                case GBA:
                    platform_str = "gba";
                    break;
                default:
                    assert_not_reached ();
            }

            var save_filename = Fingerprint.get_uid (rom, platform_str);
            save_filename = @"$save_filename.savestate";

            var save_file = save_dir_file.get_child (save_filename);
            if (!save_file.query_exists ())
                return;

            save_file_path = save_file.get_path ();

            core.load_state (save_file_path);
        } catch (Error e) {
            warning ("Couldn't save state: %s", e.message);
        }
    }
}
