// This file is part of Highscore. License: GPL-3.0+.

using GL;

public class Highscore.GLTexture : Object {
    private GLuint tex;

    public GLTexture () {
        glGenTextures (1, (GLuint[]) &tex);
    }

    ~GLTexture () {
        glDeleteTextures (1, (GLuint[]) &tex);
    }

    public void bind () {
        glBindTexture (GL_TEXTURE_2D, tex);
    }

    public void unbind () {
        glBindTexture (GL_TEXTURE_2D, 0);
    }

    public void upload (Gdk.Texture texture) {
        var downloader = new Gdk.TextureDownloader (texture);
        downloader.set_format (R8G8B8A8_PREMULTIPLIED);

        size_t stride;
        var bytes = downloader.download_bytes (out stride);

        glPixelStorei (GL_UNPACK_ROW_LENGTH, (GLint) stride / 4);
        glTexImage2D (
            GL_TEXTURE_2D,
            0,
            GL_RGBA,
            texture.width,
            texture.height,
            0,
            GL_RGBA,
            GL_UNSIGNED_BYTE,
            (GLvoid[]) bytes.get_data ()
        );
        glPixelStorei (GL_UNPACK_ROW_LENGTH, 0);
    }

    public void set_params (GLenum min_filter, GLenum mag_filter, GLenum wrap) {
        glTexParameteri (GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, (GLint) wrap);
        glTexParameteri (GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, (GLint) wrap);
        glTexParameteri (GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, (GLint) min_filter);
        glTexParameteri (GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, (GLint) mag_filter);
    }
}
