// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.OpenGLRenderer : Object, Hs.GLContext, Renderer {
    private Hs.GLProfile profile;
    private int major_version;
    private int minor_version;
    private Hs.GLFlags flags;

    private SDL.Video.Window? window;
    private SDL.Video.GL.Context? context;

    private int width;
    private int height;

    private Gdk.Texture? next_texture;
    private Gdk.Texture? texture;
    private Mutex texture_mutex;

    private uint texture_cb;

    public OpenGLRenderer (Hs.GLProfile profile, int major_version, int minor_version, Hs.GLFlags flags) {
        this.profile = profile;
        this.major_version = major_version;
        this.minor_version = minor_version;
        this.flags = flags;
    }

    public void realize () {
        SDL.Video.GL.ProfileType profile_type;

        switch (profile) {
            case CORE:
                profile_type = CORE;
                break;
            case LEGACY:
                profile_type = COMPATIBILITY;
                break;
            case ES:
                profile_type = ES;
                break;
            default:
                assert_not_reached ();
        }

        SDL.Video.GL.set_attribute (CONTEXT_PROFILE_MASK, profile_type);
        SDL.Video.GL.set_attribute (CONTEXT_MAJOR_VERSION, major_version);
        SDL.Video.GL.set_attribute (CONTEXT_MINOR_VERSION, minor_version);

        if ((flags | Hs.GLFlags.DEPTH) > 0)
            SDL.Video.GL.set_attribute (DEPTH_SIZE, 16);
        if ((flags | Hs.GLFlags.STENCIL) > 0)
            SDL.Video.GL.set_attribute (STENCIL_SIZE, 8);

        SDL.init_subsystem (SDL.InitFlag.VIDEO);
    }

    public void set_size (uint width, uint height) {
        if (window != null) {
            window.destroy ();
            window = null;
            context = null;
        }

        window = new SDL.Video.Window (
            "Highscore OpenGL renderer",
            0, 0, (int) width, (int) height,
            SDL.Video.WindowFlags.OPENGL |
            SDL.Video.WindowFlags.HIDDEN |
            SDL.Video.WindowFlags.BORDERLESS
        );

        context = SDL.Video.GL.Context.create (window);
        SDL.Video.GL.make_current (window, context);

        this.width = (int) width;
        this.height = (int) height;

        GL.glClearColor (0, 0, 0, 1);
        GL.glClear (
            GL.GL_COLOR_BUFFER_BIT |
            GL.GL_DEPTH_BUFFER_BIT |
            GL.GL_STENCIL_BUFFER_BIT
        );
    }

    public void unrealize () {
        if (texture_cb > 0) {
            Source.remove (texture_cb);
            texture_cb = 0;
        }

        window.destroy ();
        window = null;
        context = null;
        SDL.quit_subsystem (SDL.InitFlag.VIDEO);
    }

    public void* get_proc_address (string name) {
        return SDL.Video.GL.get_proc_address (name);
    }

    public void swap_buffers () {
        if (window == null)
            return;

        int width, height;
        window.get_size (out width, out height);

        int rowstride = width * 4;
        int size = height * rowstride;
        uint8[] pixels = new uint8[size];

        uint read_buffer = GL.GL_FRONT;
        GL.glGetIntegerv (GL.GL_READ_BUFFER, (int*) &read_buffer);

        if (read_buffer == GL.GL_BACK) {
            GL.glReadBuffer (GL.GL_BACK);
            GL.glReadPixels (0, 0, width, height, GL.GL_RGBA, GL.GL_UNSIGNED_BYTE, pixels);
            GL.glReadBuffer (read_buffer);
        } else {
            // The game is likely displaying garbage, so just show black screen
        }

        var bytes = new Bytes (pixels);

        texture_mutex.lock ();
        next_texture = new Gdk.MemoryTexture (width, height, R8G8B8A8, bytes, rowstride);
        texture_mutex.unlock ();

        SDL.Video.GL.swap_window (window);

        texture_cb = Idle.add (() => {
            texture_cb = 0;

            texture_mutex.lock ();

            if (next_texture == null) {
                texture_mutex.unlock ();
                return Source.REMOVE;
            }

            texture = next_texture;
            next_texture = null;

            texture_mutex.unlock ();

            invalidated ();
            return Source.REMOVE;
        });
    }

    public void run_frame () {}

    public Gdk.Texture get_texture () {
        return texture;
    }

    public bool is_flipped () {
        return true;
    }
}
