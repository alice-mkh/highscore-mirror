// This file is part of Highscore. License: GPL-3.0-or-later

#include <glib.h>
#include <vulkan/vulkan.h>
#include <SDL2/SDL_vulkan.h>

const char **
highscore_vulkan_utils_get_instance_extensions (SDL_Window *window,
                                                int        *length)
{
  guint32 n_extensions;
  const char** extensions;

  if (!SDL_Vulkan_GetInstanceExtensions (window, &n_extensions, NULL))
    return NULL;

  extensions = g_new0 (const char *, n_extensions);

  if (!SDL_Vulkan_GetInstanceExtensions (window, &n_extensions, extensions))
    return NULL;

  *length = n_extensions;

  return extensions;
}
