// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.SharedVideoBuffer : Object, FileDescriptorBased {
    public const uint MAX_FRAME_NUMBER = 1000;

    private int fd;
    private void* data;
    private size_t size;

    private struct Metadata {
        PosixExt.Semaphore semaphore;
        size_t size;

        int frame_number;

        Hs.PixelFormat format;
        Hs.Rectangle area;
        uint row_stride;
        int offset;

        Hs.Region region;
        double aspect_ratio;
        bool flipped;

        Hs.InterlacingMode interlacing_mode;
        Hs.Border overscan;
        Colorburst colorburst;

        double audio_level;
    }

    private Metadata* metadata;
    private uint8* pixels;

#if RUNNER
    public SharedVideoBuffer () {
        fd = Memfd.create ("[highscore-runner video buffer]");

        resize (0);

        if (unlikely (metadata.semaphore.init (1, 1) != 0))
            critical ("Failed to init semaphore: %s", strerror (Posix.errno));
    }
#else
    public SharedVideoBuffer (UnixInputStream stream) {
        fd = FdUtils.unwrap (stream);

        resize (0);
    }
#endif

    ~SharedVideoBuffer () {
#if RUNNER
        if (unlikely (metadata.semaphore.destroy () != 0))
            critical ("Failed to destroy semaphore: %s", strerror (Posix.errno));
#endif

        Posix.munmap (data, size);
        Posix.close (fd);
    }

#if RUNNER
    public void resize (size_t size) {
#else
    private void resize (size_t size) {
#endif
        size += sizeof (Metadata);

        if (data != null) {
            if (size == this.size)
                return;

            Posix.munmap (data, this.size);
            data = null;
        }

        this.size = size;

        if (unlikely (Posix.ftruncate (fd, size) != 0))
            critical ("Failed to truncate framebuffer: %s", strerror (Posix.errno));

        data = Posix.mmap (
            null, size,
            Posix.PROT_READ | Posix.PROT_WRITE,
            Posix.MAP_SHARED,
            fd, 0
        );

        metadata = data;
        pixels = &data[sizeof (Metadata)];

        metadata.size = size;
    }

    public int get_fd () {
        return fd;
    }

    public void lock () {
        if (unlikely (metadata.semaphore.wait () != 0))
            critical ("Failed to lock semaphore: %s", strerror (Posix.errno));
    }

    public void unlock () {
        if (unlikely (metadata.semaphore.post () != 0))
            critical ("Failed to unlock semaphore: %s", strerror (Posix.errno));
    }

#if APP
    public Hs.PixelFormat get_pixel_format () {
        return metadata.format;
    }

    public Hs.Rectangle get_area () {
        return metadata.area;
    }

    public uint get_row_stride () {
        return metadata.row_stride;
    }

    public int get_offset () {
        return metadata.offset;
    }

    public Hs.Region get_region () {
        return metadata.region;
    }

    public double get_aspect_ratio () {
        return metadata.aspect_ratio;
    }

    public bool get_flipped () {
        return metadata.flipped;
    }

    public int get_frame_number () {
        return metadata.frame_number;
    }

    public Hs.InterlacingMode get_interlacing_mode () {
        return metadata.interlacing_mode;
    }

    public Hs.Border get_overscan () {
        return metadata.overscan;
    }

    public Colorburst get_colorburst () {
        return metadata.colorburst;
    }

    public double get_audio_level () {
        return metadata.audio_level;
    }

    public bool is_empty () {
        return metadata.size <= sizeof (Metadata);
    }
#endif

    public uint8* get_pixels () {
#if APP
        resize (metadata.size);
#endif

        return pixels;
    }

#if RUNNER
    public void set_frame_data (
        int frame_number,
        Hs.PixelFormat format,
        Hs.Rectangle area,
        uint row_stride,
        int offset,
        bool flipped,
        Hs.InterlacingMode interlacing_mode,
        Hs.Border overscan,
        Colorburst colorburst
    ) {
        metadata.frame_number = frame_number;
        metadata.format = format;
        metadata.area = area;
        metadata.row_stride = row_stride;
        metadata.offset = offset;
        metadata.flipped = flipped;
        metadata.interlacing_mode = interlacing_mode;
        metadata.overscan = overscan;
        metadata.colorburst = colorburst;
    }

    public void set_region (Hs.Region region) {
        metadata.region = region;
    }

    public void set_aspect_ratio (double aspect_ratio) {
        metadata.aspect_ratio = aspect_ratio;
    }

    public void set_audio_level (double audio_level) {
        metadata.audio_level = audio_level;
    }
#endif
}
