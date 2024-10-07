// This file is part of Highscore. License: GPL-3.0-or-later

using GL;
using EGL;

public errordomain Highscore.DmabufError {
    UNAVAILABLE,
    EXPORT_FAILED,
}

public class Highscore.Dmabuf : Object, FileDescriptorBased {
    private int width;
    private int height;
    private int fourcc;
    private uint64 modifier;
    private int offset;
    private int stride;
    private int fd;

    public GLuint texture { get; private set; }

#if RUNNER_PROCESS
    public Dmabuf.export (GLuint texture) throws DmabufError {
        if (!check_available ())
            throw new DmabufError.UNAVAILABLE ("Dmabuf support unavailable");

        this.texture = texture;

        bool ret = export_dmabuf (
            texture,
            out width,
            out height,
            out fourcc,
            out modifier,
            out offset,
            out stride,
            out fd
        );

        if (!ret)
            throw new DmabufError.EXPORT_FAILED ("Dmabuf export failed");

        debug ("Exported a %d×%d dmabuf texture", width, height);
    }
#else
    public Dmabuf (
        int width,
        int height,
        int fourcc,
        uint64 modifier,
        int offset,
        int stride,
        int fd
    ) {
        this.width = width;
        this.height = height;
        this.fourcc = fourcc;
        this.modifier = modifier;
        this.offset = offset;
        this.stride = stride;
        this.fd = fd;
    }

    public void import () {
        texture = import_dmabuf (
            width, height, fourcc, modifier, offset, stride, fd
        );

        debug ("Imported a %d×%d dmabuf texture", width, height);
    }
#endif

    ~Dmabuf () {
        if (fd > 0)
            Posix.close (fd);
    }

    public void get_metadata (
        out int width,
        out int height,
        out int fourcc,
        out uint64 modifier,
        out int offset,
        out int stride
    ) {
        width = this.width;
        height = this.height;
        fourcc = this.fourcc;
        modifier = this.modifier;
        offset = this.offset;
        stride = this.stride;
    }

    public int get_fd () {
        return fd;
    }

#if RUNNER_PROCESS
    private static extern bool check_available ();

    private static extern bool export_dmabuf (
        GLuint texture,
        out GLint width,
        out GLint height,
        out EGLint fourcc,
        out EGLuint64KHR modifier,
        out EGLint offset,
        out EGLint stride,
        out int fd
    );
#else
    private static extern GLuint import_dmabuf (
        GLint width,
        GLint height,
        EGLint fourcc,
        EGLuint64KHR modifier,
        EGLint offset,
        EGLint stride,
        uint fd
    );
#endif
}
