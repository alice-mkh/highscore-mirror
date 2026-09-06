// This file is part of Highscore. License: GPL-3.0-or-later

using GL;

internal class Highscore.OpenGLRenderer : Object, Hs.GLContext, Renderer {
    public signal void set_dmabuf (Dmabuf[]? dmabufs);

    private class BufferData {
        public SharedVideoBuffer buffer;
        public Dmabuf? dmabuf;
        public GLuint framebuffer;
        public GLuint texture;
        public GLuint renderbuffer;
    }

    private BufferData[] buffer_data;

    private Hs.GLAPI api;
    private int major_version;
    private int minor_version;
    private Hs.GLFlags flags;

    private Gdk.GLContext context;

    private int width;
    private int height;

    private Hs.InterlacingMode interlacing_mode;
    private Hs.Border overscan;
    private Colorburst colorburst;

    private bool invalidated;
    private int current_buffer;

    public OpenGLRenderer (
        SharedVideoBuffer[] buffers,
        Hs.GLAPI api,
        int major_version,
        int minor_version,
        Hs.GLFlags flags
    ) {
        this.api = api;
        this.major_version = major_version;
        this.minor_version = minor_version;
        this.flags = flags;

        buffer_data = {};

        foreach (var buffer in buffers) {
            var data = new BufferData ();

            data.buffer = buffer;

            buffer_data += data;
        }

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

        if (unlikely (major_version * 10 + minor_version > major * 10 + minor)) {
            unrealize ();

            throw new Hs.GLContextError.INCOMPATIBLE_VERSION (
                "Mismatching GL version: requested %d.%d, available %d.%d",
                major_version, minor_version,
                major, minor
            );
        }

        foreach (var data in buffer_data)
            glGenFramebuffers (1, (GLuint[]) &data.framebuffer);

        return true;
    }

    public void set_size (uint width, uint height) {
        if ((int) width == this.width && (int) height == this.height)
            return;

        this.width = (int) width;
        this.height = (int) height;

        Dmabuf[] dmabufs = {};

        foreach (var data in buffer_data) {
            glBindFramebuffer (GL_FRAMEBUFFER, data.framebuffer);

            if (data.texture > 0)
                glDeleteTextures (1, (GLuint[]) &data.texture);

            if (data.renderbuffer > 0)
                glDeleteRenderbuffers (1, (GLuint[]) &data.renderbuffer);

            glGenTextures (1, (GLuint[]) &data.texture);
            glBindTexture (GL_TEXTURE_2D, data.texture);

            glTexImage2D (
                GL_TEXTURE_2D, 0, GL_RGBA8,
                this.width, this.height,
                0, GL_RGBA, GL_UNSIGNED_BYTE, null
            );
            glTexParameteri (GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
            glTexParameteri (GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
            glTexParameteri (GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
            glTexParameteri (GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);

            try {
                data.dmabuf = new Dmabuf.export (data.texture);
            } catch (Error e) {
                debug (e.message);
                data.dmabuf = null;
            }

            glFramebufferTexture2D (
                GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0,
                GL_TEXTURE_2D, data.texture, 0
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

                glGenRenderbuffers (1, (GLuint[]) &data.renderbuffer);
                glBindRenderbuffer (GL_RENDERBUFFER, data.renderbuffer);
                glRenderbufferStorage (GL_RENDERBUFFER, format, this.width, this.height);
                glBindRenderbuffer (GL_RENDERBUFFER, 0);

                glFramebufferRenderbuffer (
                    GL_FRAMEBUFFER, attachment,
                    GL_RENDERBUFFER, data.renderbuffer
                );
            } else {
                data.renderbuffer = 0;
            }

            var status = glCheckFramebufferStatus (GL_FRAMEBUFFER);
            if (unlikely (status != GL_FRAMEBUFFER_COMPLETE))
                critical ("Framebuffer not complete: %d", (int) status);

            glBindTexture (GL_TEXTURE_2D, 0);

            glClearColor (0, 0, 0, 1);
            glClear (
                GL_COLOR_BUFFER_BIT |
                GL_DEPTH_BUFFER_BIT |
                GL_STENCIL_BUFFER_BIT
            );

            data.buffer.lock ();

            if (likely (data.dmabuf != null))
                data.buffer.resize (0);
            else
                data.buffer.resize (height * width * 4);

            data.buffer.unlock ();

            if (likely (data.dmabuf != null))
                dmabufs += data.dmabuf;
        }

        glBindFramebuffer (GL_FRAMEBUFFER, 0);

        set_dmabuf (dmabufs.length > 0 ? dmabufs : null);
    }

    public void unrealize () {
        foreach (var data in buffer_data) {
            if (likely (data.texture > 0)) {
                glDeleteTextures (1, (GLuint[]) &data.texture);
                data.texture = 0;
            }

            if (likely (data.renderbuffer > 0)) {
                glDeleteRenderbuffers (1, (GLuint[]) &data.renderbuffer);
                data.renderbuffer = 0;
            }

            if (likely (data.framebuffer > 0)) {
                glDeleteFramebuffers (1, (GLuint[]) &data.framebuffer);
                data.framebuffer = 0;
            }
        }

        context = null;
        width = 0;
        height = 0;
    }

    public uint get_default_framebuffer () {
        if (unlikely (current_buffer < 0)) {
            warning ("Calling get_default_framebuffer() outside of a frame");
            return buffer_data[0].framebuffer;
        }

        return buffer_data[current_buffer].framebuffer;
    }

    public void* get_proc_address (string name) {
        return EGL.get_proc_address (name);
    }

    public void swap_buffers () {
        if (unlikely (current_buffer < 0))
            return;

        glFlush ();

        var data = buffer_data[current_buffer];
        var buffer = data.buffer;

        buffer.lock ();

        if (likely (data.dmabuf != null)) {
            // UI process already got the data, nothing to do here
        } else {
            // Slow path, read pixels into the same framebuffer as for
            // software rendering
            GLuint prev_fbo = 0;
            glGetIntegerv (GL_READ_FRAMEBUFFER_BINDING, (GLint[]) &prev_fbo);

            glBindFramebuffer (GL_READ_FRAMEBUFFER, data.framebuffer);

            var fb = buffer.get_pixels ();
            glReadPixels (0, 0, width, height, GL_RGBA, GL_UNSIGNED_BYTE, (GL.GLvoid[]) fb);

            glBindFramebuffer (GL_READ_FRAMEBUFFER, prev_fbo);
        }

        invalidated = true;

        buffer.unlock ();
    }

    public void set_interlacing (Hs.InterlacingMode mode) {
        var buffer = buffer_data[current_buffer].buffer;

        buffer.lock ();
        interlacing_mode = mode;
        buffer.unlock ();
    }

    public void set_overscan (Hs.Border overscan) {
        var buffer = buffer_data[current_buffer].buffer;

        buffer.lock ();
        this.overscan = overscan;
        buffer.unlock ();
    }

    public void set_colorburst (float cycle_length, float line_offset, float frame_offset) {
        var buffer = buffer_data[current_buffer].buffer;

        buffer.lock ();
        colorburst = {
            cycle_length,
            line_offset,
            frame_offset,
        };
        buffer.unlock ();
    }

    // Frontend functions

    public void start_frame (int which) {
        if (unlikely (width == 0 || height == 0 || context == null))
            return;

        current_buffer = which;
    }

    public bool end_frame (int frame_number, int next_buffer) {
        if (unlikely (width == 0 || height == 0))
            return false;

        var buffer = buffer_data[current_buffer].buffer;
        Hs.Rectangle area = { 0, 0, width, height };

        buffer.lock ();
        bool ret = invalidated;

        if (likely (invalidated)) {
            buffer.set_frame_data (
                frame_number,
                R8G8B8X8, area, width * 4, 0, FLIPPED in flags,
                interlacing_mode, overscan, colorburst
            );
        }

        invalidated = false;
        buffer.unlock ();

        current_buffer = next_buffer;

        return ret;
    }

    public Colorburst get_colorburst () {
        return colorburst;
    }
}
