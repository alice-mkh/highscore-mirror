// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.SoftwareRenderer : Object, Hs.SoftwareContext, Renderer {
    private uint width;
    private uint height;
    private Hs.PixelFormat format;

    private Hs.Rectangle area;
    private uint row_stride;

    private uint8[] frame_buffer;

    private Gdk.Texture? texture;

    public SoftwareRenderer (uint width, uint height, Hs.PixelFormat format) {
        this.width = width;
        this.height = height;
        this.format = format;

        this.area.init (0, 0, (int) width, (int) height);
        this.row_stride = width * format.get_pixel_size ();

        frame_buffer = new uint8[height * width * format.get_pixel_size ()];
    }

    public void set_area (Hs.Rectangle area) {
        this.area = area;
    }

    public void set_row_stride (uint row_stride) {
        this.row_stride = row_stride;
    }

    public void* get_framebuffer () {
        return frame_buffer;
    }

    public void run_frame () {
        var bytes = new Bytes (frame_buffer);

        if (area.x != 0 || area.y != 0 || area.width != width || area.height != height) {
            int pixel_size = format.get_pixel_size ();
            size_t offset = area.y * row_stride + area.x * pixel_size;
            size_t size = row_stride * (area.height - 1) + area.width * pixel_size;
            bytes = new Bytes.from_bytes (bytes, offset, size);
        }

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

        invalidated ();
    }

    public Gdk.Texture get_texture () {
        return texture;
    }

    public bool is_flipped () {
        return false;
    }
}
