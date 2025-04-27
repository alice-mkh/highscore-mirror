// This file is part of Highscore. License: GPL-3.0-or-later

namespace EGL {
    [CCode (cheader_filename = "epoxy/egl_generated.h", cname = "eglGetProcAddress")]
    public void* get_proc_address (string name);
}
