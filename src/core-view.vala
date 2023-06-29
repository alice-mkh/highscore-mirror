// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.CoreView : Gtk.Widget {
    private Hs.Core core;
    private uint main_loop;

    private uint width;
    private uint height;
    private uint rowstride;
    private Hs.PixelFormat format;

    private uint8[] frame_buffer;

    public CoreView (string core_name) {
        var register = CoreRegister.get_register ();
        var registrar = register.get_core_registrar (core_name);

        core = registrar.get_core ();

        core.request_framebuffer.connect ((width, height, rowstride, format) => {
            this.width = width;
            this.height = height;
            this.rowstride = rowstride;
            this.format = format;

            frame_buffer = new uint8[height * rowstride];

            return frame_buffer;
        });
    }

    ~CoreView () {
        stop ();
    }

    static construct {
        set_layout_manager_type (typeof (Gtk.BinLayout));
        set_css_name ("core-view");
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        if (frame_buffer == null)
            return;

        // TODO
        double aspect_ratio = width / (double) height;

        var bytes = new Bytes (frame_buffer);
        var texture = new Gdk.MemoryTexture ((int) width, (int) height, R8G8B8A8_PREMULTIPLIED, bytes, rowstride);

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

        snapshot.append_scaled_texture (texture, NEAREST, rect);
    }

    public void load_rom (File rom) {
        try {
            core.load_rom (rom.get_path ());
        } catch (Error e) {
            assert_not_reached ();
        }
    }

    public void start () {
        double framerate = core.get_framerate ();

        var source = new FrameSource (framerate);
        source.set_callback (run_frame);

        main_loop = source.attach ();
    }

    public void stop () {
        core.reset ();
        Source.remove (main_loop);
        main_loop = 0;
    }

    private bool run_frame () {
        if (main_loop == 0)
            return false;

        core.run_frame ();

        queue_draw ();

        return true;
    }
}
