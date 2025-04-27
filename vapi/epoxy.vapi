// This file is part of Highscore. License: GPL-3.0-or-later

namespace Epoxy {
    [CCode (cheader_filename = "epoxy/egl.h")]
    public bool has_egl ();

    [CCode (cheader_filename = "epoxy/gl.h")]
    public int gl_version ();
}
