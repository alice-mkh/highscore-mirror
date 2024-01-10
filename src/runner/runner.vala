// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Runner : Object {
    public signal void stopped (string? error);
    public signal void redraw ();
    public signal void screen_layout_changed (bool animate);
    public signal void secondary_screen_layout_changed (bool animate);

    public Game game { get; construct; }

    public bool uses_pointer { get; set; }
    public bool running { get; private set; }

    public bool flipped { get; private set; }
    public Gdk.Texture? texture { get; private set; }

    private string core_name;
    private RunnerProcess process;
    private RunnerProxy proxy;
    private InputHandler input_handler;

    public Object? platform_proxy { get; private set; }
    public Object? addon_proxy { get; private set; }
    public SharedInputBuffer input_buffer { get; private set; }
    public RunnerDelegate delegate { get; private set; }
    public string view_name { get; set; }
    public string secondary_view_name { get; set; }

    private SharedVideoBuffer video_buffer;
    private double aspect_ratio;
    private ScreenLayout screen_layout;
    private ScreenLayout? secondary_screen_layout;

    private Screen[] screens;

    public Runner (string core_name, Game game) {
        Object (game: game);

        this.core_name = core_name;

        process = new RunnerProcess (
            core_name, game.platform.platform.get_name ()
        );

        process.stopped.connect (error => {
            running = false;
            stopped (error);
        });

        set_screens ({
            new Screen (0, {{ 0, 0 }, { 1, 1 }})
        });
        screen_layout = new SingleLayout (0);

        input_handler = new InputHandler (this);

        delegate = create_delegate ();
    }

    private RunnerDelegate create_delegate () {
        var type = game.platform.runner_delegate_type;

        if (type == Type.NONE && game.platform.parent != null)
            type = game.platform.parent.runner_delegate_type;

        if (type == Type.NONE)
            type = typeof (RunnerDelegate);

        return Object.new (type, runner: this) as RunnerDelegate;
    }

    private async void start_process () throws Error {
        yield process.start ();

        proxy = process.proxy;
        platform_proxy = process.platform_proxy;
        addon_proxy = process.addon_proxy;

        input_buffer = new SharedInputBuffer (yield proxy.get_input_buffer ());
        video_buffer = new SharedVideoBuffer (yield proxy.get_video_buffer ());

        running = true;

        proxy.redraw.connect (handle_redraw);

        video_buffer.lock ();
        bool empty = video_buffer.is_empty ();
        video_buffer.unlock ();

        if (!empty)
            handle_redraw ();
    }

    private void handle_redraw () {
        video_buffer.lock ();

        if (!video_buffer.get_invalidated ()) {
            video_buffer.unlock ();
            return;
        }

        aspect_ratio = video_buffer.get_aspect_ratio ();
        flipped = video_buffer.get_flipped ();

        var area = video_buffer.get_area ();
        var row_stride = video_buffer.get_row_stride ();
        var format = video_buffer.get_pixel_format ();
        var pixels = video_buffer.get_pixels ();

        int pixel_size = format.get_pixel_size ();
        size_t offset = area.y * row_stride + area.x * pixel_size;
        size_t size = row_stride * (area.height - 1) + area.width * pixel_size;

        var bytes = create_bytes (pixels + offset, size);
        video_buffer.unlock ();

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

        texture = new Gdk.MemoryTexture (
            (int) area.width,
            (int) area.height,
            gdk_format,
            bytes,
            row_stride
        );

        redraw ();
    }

    public async void start () throws Error requires (!running) {
        yield start_process ();

        yield delegate.before_load ();

        var save_location = get_save_location ();

        yield proxy.load_rom (game.file.get_path (), save_location.get_path ());

        yield delegate.after_load ();

        yield proxy.start ();

        input_handler.start ();
    }

    public async void stop () throws Error {
        if (!running)
            return;

        yield process.stop ();
        proxy = null;
        stopped (null);
    }

    public async void reset () throws Error requires (running) {
        yield delegate.before_reset ();
        yield proxy.reset ();
        yield delegate.after_reset ();
    }

    public async void pause () throws Error requires (running) {
        yield proxy.pause ();
        yield delegate.pause ();
    }

    public async void resume () throws Error requires (running) {
        try {
            yield delegate.resume ();
            yield proxy.resume ();
        } catch (Error e) {
            stopped (e.message);
        }
    }

    private File get_save_dir () {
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

    public async bool load_state () throws Error requires (running) {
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
        yield proxy.load_state (savestate_file.get_path ());

        // Metadata
        var keyfile = new KeyFile ();
        keyfile.load_from_file (metadata_file.get_path (), KeyFileFlags.NONE);

        yield delegate.load_state (keyfile);

        return true;
    }

    public async bool save_state () throws Error requires (running) {
        var save_dir = get_save_dir ();
        if (!save_dir.query_exists ())
            save_dir.make_directory_with_parents ();

        // Save
        yield proxy.save_data ();

        // Savestate
        var savestate_file = save_dir.get_child (@"$(game.uid).savestate");
        yield proxy.save_state (savestate_file.get_path ());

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
        keyfile.set_string ("Metadata", "Core", core_name);

        keyfile.set_boolean ("Screenshot", "Flipped", flipped);
        keyfile.set_double ("Screenshot", "Aspect Ratio", get_aspect_ratio ());

        yield delegate.save_state (keyfile);

        keyfile.save_to_file (metadata_file.get_path ());

        return true;
    }

    public double get_aspect_ratio () requires (running) {
        return aspect_ratio;
    }

    public void set_controller_type (uint player, string? type) {
        input_handler.set_controller_type (player, type);
    }

    public void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        if (running)
            input_handler.gamepad_button_pressed (gamepad, button);
    }

    public void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        if (running)
            input_handler.gamepad_button_released (gamepad, button);
    }

    public void gamepad_analog_moved (Gamepad gamepad, Gamepad.Analog analog, double x, double y) {
        if (running)
            input_handler.gamepad_analog_moved (gamepad, analog, x, y);
    }

    public bool key_pressed (int keycode) {
        if (running)
            return input_handler.key_pressed (keycode);

        return false;
    }

    public void key_released (int keycode) {
        if (running)
            input_handler.key_released (keycode);
    }

    public bool drag_begin (int screen_id, double x, double y) {
        if (running)
            return input_handler.drag_begin (screen_id, x, y);

        return false;
    }

    public void drag_update (double x, double y) {
        if (running)
            input_handler.drag_update (x, y);
    }

    public void drag_end (double x, double y) {
        if (running)
            input_handler.drag_end (x, y);
    }

    public Gtk.Widget? create_header_widget () {
        return delegate.create_header_widget ();
    }

    public ScreenLayout get_screen_layout () {
        return screen_layout;
    }

    public void set_screen_layout (ScreenLayout layout, bool animate) {
        screen_layout = layout;

        screen_layout_changed (animate);
    }

    public ScreenLayout? get_secondary_screen_layout () {
        return secondary_screen_layout;
    }

    public void set_secondary_screen_layout (ScreenLayout? layout, bool animate) {
        secondary_screen_layout = layout;

        secondary_screen_layout_changed (animate);
    }

    public void secondary_view_closed () {
        delegate.secondary_view_closed ();
    }

    public void set_screens (Screen[] screens) {
        this.screens = screens;
    }

    public Screen[] get_screens () {
        return screens;
    }
}
