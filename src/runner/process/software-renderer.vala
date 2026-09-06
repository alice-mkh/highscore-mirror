// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.SoftwareRenderer : Object, Hs.SoftwareContext, Renderer {
    private SharedVideoBuffer[] buffers;
    private uint width;
    private uint height;
    private Hs.PixelFormat format;

    private Hs.Rectangle area;
    private uint row_stride;
    private int offset;

    private Hs.InterlacingMode interlacing_mode;
    private Hs.Border overscan;
    private Colorburst colorburst;

    private bool invalidated;
    private int current_buffer;

    public SoftwareRenderer (SharedVideoBuffer[] buffers, uint width, uint height, Hs.PixelFormat format) {
        this.buffers = buffers;
        this.width = width;
        this.height = height;
        this.format = format;

        area.init (0, 0, (int) width, (int) height);
        row_stride = width * format.get_pixel_size ();

        interlacing_mode = NONE;
        overscan.init (0, 0);

        foreach (var buffer in buffers) {
            buffer.lock ();
            buffer.resize (height * width * format.get_pixel_size ());
            buffer.unlock ();
        }
    }

    public void set_area (Hs.Rectangle area) {
        this.area = area;
    }

    public void set_row_stride (uint row_stride) {
        this.row_stride = row_stride;
    }

    public void set_offset (int offset) {
        this.offset = offset;
    }

    public void set_interlacing (Hs.InterlacingMode mode) {
        interlacing_mode = mode;
    }

    public void set_overscan (Hs.Border overscan) {
        this.overscan = overscan;
    }

    public void set_colorburst (float cycle_length, float line_offset, float frame_offset) {
        colorburst = {
            cycle_length,
            line_offset,
            frame_offset,
        };
    }

    public void* acquire_framebuffer () {
        var buffer = buffers[current_buffer];

        buffer.lock ();
        return buffer.get_pixels ();
    }

    public void release_framebuffer () {
        invalidated = true;
        buffers[current_buffer].unlock ();
    }

    // Frontend functions

    public void start_frame (int which) {
        current_buffer = which;
    }

    public bool end_frame (int frame_number, int next_buffer) {
        var buffer = buffers[current_buffer];

        buffer.lock ();

        if (unlikely (!invalidated)) {
            buffer.unlock ();
            return false;
        }

        invalidated = false;
        buffer.set_frame_data (
            frame_number,
            format, area, row_stride, offset, false,
            interlacing_mode, overscan, colorburst
        );
        buffer.unlock ();

        current_buffer = next_buffer;

        return true;
    }

    public Colorburst get_colorburst () {
        return colorburst;
    }
}
