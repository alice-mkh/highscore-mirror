// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore {
    public Bytes create_bytes_real (uint8[] data) {
        return new Bytes (data);
    }

    [CCode (cname="highscore_create_bytes_real")]
    public extern Bytes create_bytes (void* data, size_t size);

    public inline void set_bit (ref uint32 bitfield, int offset, bool value) {
        if (value)
            bitfield |= 1 << offset;
        else
            bitfield &= ~(1 << offset);
    }
}
