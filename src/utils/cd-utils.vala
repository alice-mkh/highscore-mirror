// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.CdUtils {
    public string[] get_disc_extra_paths (string original, Mirage.Disc disc) {
        var filenames = new Gee.TreeSet<string> ((a, b) => strcmp (a, b));

        disc.enumerate_sessions (session => {
            return session.enumerate_tracks (track => {
                return track.enumerate_fragments (fragment => {
                    var main = fragment.main_data_get_filename ();
                    if (main != null && main != original)
                        filenames.add (main);

                    var subchannel = fragment.subchannel_data_get_filename ();
                    if (subchannel != null && main != original)
                        filenames.add (subchannel);

                    return true;
                });
            });
        });

        return filenames.to_array ();
    }

    public bool find_magic_string (Mirage.Track track, string magic) throws Error {
        var start = track.get_track_start ();
        var length = track.layout_get_length ();

        var sector = Object.new (typeof (Mirage.Sector), null) as Mirage.Sector;
        unowned uint8[] buffer;

        for (int i = start; i < length; i++) {
            if (!track.read_sector (i, false, sector))
                return false;

            if (!sector.get_data (out buffer))
                return false;

            if (find_magic_in_buffer (buffer, magic))
                return true;
        }

        return false;
    }

    private bool find_magic_in_buffer (uint8[] data, string magic) {
        for (int i = 0; i < data.length - magic.length; i++) {
            if (Posix.memcmp (&data[i], magic, magic.length) == 0)
                return true;
        }

        return false;
    }

    public string get_disc_checksum (Mirage.Disc disc) throws Error {
        var builder = new StringBuilder ();

        disc.enumerate_sessions (session => {
            return session.enumerate_tracks (track => {
                try {
                    uint32 crc = get_track_crc (track);

                    if (crc == 0)
                        return true;

                    builder.append_printf ("%08x", crc);
                } catch (Error e) {
                    critical ("Failed to get track checksum: %s", e.message);
                    return false;
                }

                return true;
            });
        });

        return Checksum.compute_for_string (MD5, builder.free_and_steal ());
    }

    private uint32 get_track_crc (Mirage.Track track) throws Error {
        int start = track.get_track_start ();
        int length = track.layout_get_length ();

        var sector = Object.new (typeof (Mirage.Sector), null) as Mirage.Sector;
        uint32 crc = 0;

        unowned uint8[] sector_data;

        for (int i = start; i < length; i++) {
            if (!track.read_sector (i, false, sector))
                continue;

            if (!sector.get_data (out sector_data))
                continue;

            crc = CrcUtils.calculate_crc32_fast (crc, sector_data, true);
        }

        return crc;
    }
}
