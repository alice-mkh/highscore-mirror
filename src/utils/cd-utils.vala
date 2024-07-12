// This file is part of Highscore. License: GPL-3.0+.

namespace Highscore.CdUtils {
    public string[] get_bin_filenames (Mirage.Disc disc) {
        var filenames = new Gee.TreeSet<string> ((a, b) => strcmp (a, b));

        disc.enumerate_sessions (session => {
            return session.enumerate_tracks (track => {
                return track.enumerate_fragments (fragment => {
                    var main = fragment.main_data_get_filename ();
                    if (main != null)
                        filenames.add (main);

                    var subchannel = fragment.subchannel_data_get_filename ();
                    if (subchannel != null)
                        filenames.add (subchannel);

                    return true;
                });
            });
        });

        return filenames.to_array ();
    }

    public string[] get_bin_filenames_for_track (Mirage.Track track) {
        var filenames = new Gee.TreeSet<string> ((a, b) => strcmp (a, b));

        track.enumerate_fragments (fragment => {
            var main = fragment.main_data_get_filename ();
            if (main != null)
                filenames.add (main);

            return true;
        });

        return filenames.to_array ();
    }

    public bool find_magic_string (Mirage.Track track, string magic) throws Error {
        var start = track.get_track_start ();
        var length = track.layout_get_length ();

        for (int i = start; i < length; i++) {
            var sector = track.get_sector (i, false);

            uint8[] buffer;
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

}
