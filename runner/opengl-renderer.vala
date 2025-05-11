// This file is part of Highscore. License: GPL-3.0-or-later

using GL;

public class Highscore.OpenGLRenderer : Object, Hs.GLContext, Renderer {
    public signal void set_dmabuf (Dmabuf? dmabuf);

    private SharedVideoBuffer buffer;
    private Dmabuf? dmabuf;

    private Hs.GLAPI api;
    private int major_version;
    private int minor_version;
    private Hs.GLFlags flags;

    private Gdk.GLContext context;
    private GLuint framebuffer;
    private GLuint texture;
    private GLuint renderbuffer;

    private int width;
    private int height;

    private int invalidated;

    private Hs.InterlacingMode interlacing_mode;
    private Hs.Border overscan;
    private int colorburst_phase;

    public OpenGLRenderer (
        SharedVideoBuffer buffer,
        Hs.GLAPI api,
        int major_version,
        int minor_version,
        Hs.GLFlags flags
    ) {
        this.buffer = buffer;
        this.api = api;
        this.major_version = major_version;
        this.minor_version = minor_version;
        this.flags = flags;

        interlacing_mode = NONE;
        overscan.init (0, 0);
    }

    public bool realize () throws Error {
        var display = Gdk.Display.get_default ();
        context = display.create_gl_context ();

        context.set_required_version (major_version, minor_version);

        if (api == GLES)
            context.allowed_apis = Gdk.GLAPI.GLES;
        else
            context.allowed_apis = Gdk.GLAPI.GL;

        context.realize ();
        context.make_current ();

        int major, minor;
        context.get_version (out major, out minor);

        if (major_version * 10 + minor_version > major * 10 + minor) {
            unrealize ();

            throw new Hs.GLContextError.INCOMPATIBLE_VERSION (
                "Mismatching GL version: requested %d.%d, available %d.%d",
                major_version, minor_version,
                major, minor
            );
        }

        glGenFramebuffers (1, (GLuint[]) &framebuffer);

        return true;
    }

    public void set_size (uint width, uint height) {
        if ((int) width == this.width && (int) height == this.height)
            return;

        this.width = (int) width;
        this.height = (int) height;

        glBindFramebuffer (GL_FRAMEBUFFER, framebuffer);

        if (texture > 0)
            glDeleteTextures (1, (GLuint[]) &texture);

        glGenTextures (1, (GLuint[]) &texture);
        glBindTexture (GL_TEXTURE_2D, texture);

        glTexImage2D (
            GL_TEXTURE_2D, 0, GL_RGBA8,
            this.width, this.height,
            0, GL_RGBA, GL_UNSIGNED_BYTE, null
        );
        glTexParameteri (GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
        glTexParameteri (GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
        glTexParameteri (GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri (GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);

        if (!(DIRECT_FB_ACCESS in flags)) {
            try {
                dmabuf = new Dmabuf.export (texture);
            } catch (Error e) {
                debug (e.message);
                dmabuf = null;
            }
        } else {
            dmabuf = null;
        }

        glFramebufferTexture2D (
            GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0,
            GL_TEXTURE_2D, texture, 0
        );

        if (DEPTH in flags) {
            GLenum format, attachment;

            if (STENCIL in flags) {
                format = GL_DEPTH24_STENCIL8;
                attachment = GL_DEPTH_STENCIL_ATTACHMENT;
            } else {
                format = GL_DEPTH_COMPONENT24;
                attachment = GL_DEPTH_ATTACHMENT;
            }

            glGenRenderbuffers (1, (GLuint[]) &renderbuffer);
            glBindRenderbuffer (GL_RENDERBUFFER, renderbuffer);
            glRenderbufferStorage (GL_RENDERBUFFER, format, this.width, this.height);
            glBindRenderbuffer (GL_RENDERBUFFER, 0);

            glFramebufferRenderbuffer (
                GL_FRAMEBUFFER, attachment,
                GL_RENDERBUFFER, renderbuffer
            );
        } else {
            renderbuffer = 0;
        }

        var status = glCheckFramebufferStatus (GL_FRAMEBUFFER);
        if (status != GL_FRAMEBUFFER_COMPLETE)
            critical ("Framebuffer not complete: %d", (int) status);

        glBindTexture (GL_TEXTURE_2D, 0);

        glClearColor (0, 0, 0, 1);
        glClear (
            GL_COLOR_BUFFER_BIT |
            GL_DEPTH_BUFFER_BIT |
            GL_STENCIL_BUFFER_BIT
        );

        buffer.lock ();

        if (dmabuf != null)
            buffer.resize (0);
        else
            buffer.resize (height * width * 4);

        buffer.unlock ();
        set_dmabuf (dmabuf);
    }

    public void unrealize () {
        if (texture > 0) {
            glDeleteTextures (1, (GLuint[]) &texture);
            texture = 0;
        }

        if (renderbuffer > 0) {
            glDeleteRenderbuffers (1, (GLuint[]) &renderbuffer);
            renderbuffer = 0;
        }

        if (framebuffer > 0) {
            glDeleteFramebuffers (1, (GLuint[]) &framebuffer);
            framebuffer = 0;
        }

        context = null;
        width = 0;
        height = 0;
    }

    public uint get_default_framebuffer () {
        return framebuffer;
    }

    public void* get_proc_address (string name) {
        return EGL.get_proc_address (name);
    }

    public void* acquire_framebuffer () {
        if (dmabuf != null) {
            critical ("Direct framebuffer access is not allowed when using dmabuf");
            return null;
        }

        buffer.lock ();

        return buffer.get_pixels ();
    }

    public void release_framebuffer () {
        if (dmabuf != null) {
            critical ("Direct framebuffer access is not allowed when using dmabuf");
            return;
        }

        buffer.unlock ();
    }

    public void swap_buffers () {
        glFlush ();

        if (dmabuf != null || DIRECT_FB_ACCESS in flags) {
            // UI process already got the data, nothing to do here
        } else {
            // Slow path, read pixels into the same framebuffer as for
            // software rendering
            glBindFramebuffer (GL_FRAMEBUFFER, framebuffer);

            var buffer = acquire_framebuffer ();
            glReadPixels (0, 0, width, height, GL_RGBA, GL_UNSIGNED_BYTE, (GL.GLvoid[]) buffer);
            release_framebuffer ();
        }

        AtomicInt.set (ref invalidated, 1);
    }

    public void set_interlacing (Hs.InterlacingMode mode) {
        buffer.lock ();
        interlacing_mode = mode;
        buffer.unlock ();
    }

    public void set_overscan (Hs.Border overscan) {
        buffer.lock ();
        this.overscan = overscan;
        buffer.unlock ();
    }

    public void set_colorburst_phase (int phase) {
        buffer.lock ();
        colorburst_phase = phase;
        buffer.unlock ();
    }

    // Frontend functions

    public void start_frame () {
    }

    public bool end_frame () {
        if (width == 0 || height == 0)
            return false;

        Hs.Rectangle area = { 0, 0, width, height };

        buffer.lock ();
        buffer.set_frame_data (
            R8G8B8X8, area, width * 4, FLIPPED in flags,
            interlacing_mode, overscan, colorburst_phase
        );
        buffer.unlock ();

        return true;
    }
}
