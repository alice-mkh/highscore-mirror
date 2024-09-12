// This file is part of Highscore. License: GPL-3.0-or-later

using GL;
using EGL;

namespace Highscore.DmabufUtils {
    public struct Data {
        int width;
        int height;
        int fourcc;
        uint64 modifier;
        int offset;
        int stride;
        int fd;
    }

    public extern bool check_available ();

    private extern bool export_dmabuf (
        GLuint texture,
        out GLint width,
        out GLint height,
        out EGLint fourcc,
        out EGLuint64KHR modifier,
        out EGLint offset,
        out EGLint stride,
        out int fd
    );

    private extern GLuint import_dmabuf (
        GLint width,
        GLint height,
        EGLint fourcc,
        EGLuint64KHR modifier,
        EGLint offset,
        EGLint stride,
        uint fd
    );

    public Data? export (GLuint texture) {
        Data data = {};

        bool ret = export_dmabuf (
            texture,
            out data.width,
            out data.height,
            out data.fourcc,
            out data.modifier,
            out data.offset,
            out data.stride,
            out data.fd
        );

        if (!ret)
            return null;

        return data;
    }

    public GLuint import (Data data) {
        return import_dmabuf (
            data.width,
            data.height,
            data.fourcc,
            data.modifier,
            data.offset,
            data.stride,
            data.fd
        );
    }
}
