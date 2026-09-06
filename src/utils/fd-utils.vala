// This file is part of Highscore. License: GPL-3.0-or-later

// Workaround for sending and receiving file descriptors over DBus
namespace Highscore.FdUtils {
    internal UnixInputStream wrap (FileDescriptorBased fd_based) {
        return new UnixInputStream (fd_based.get_fd (), false);
    }

    internal int unwrap (UnixInputStream stream) {
        stream.close_fd = false;

        int fd = stream.get_fd ();

        try {
            stream.close ();
        } catch (Error e) {
            critical ("Failed to close FD wrapper stream: %s", e.message);
        }

        return fd;
    }
}
