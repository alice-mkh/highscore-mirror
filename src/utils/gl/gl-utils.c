// This file is part of Highscore. License: GPL-3.0-or-later

#include <glib.h>

#include <epoxy/egl.h>

char *
highscore_gl_utils_get_vendor (void)
{
  EGLDisplay display = eglGetCurrentDisplay ();

  if (G_LIKELY (display))
    return g_strdup (eglQueryString (display, EGL_VENDOR));

  return NULL;
}
