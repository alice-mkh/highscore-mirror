// This file is part of Highscore. License: GPL-3.0-or-later

using Vulkan;

namespace SDLExt {
    namespace Video {
        [Version (since = "2.0.0")]
        [Flags, CCode (cname = "SDL_WindowFlags", cprefix = "SDL_WINDOW_", cheader_filename = "SDL2/SDL_video.h")]
        public enum WindowFlags {
            VULKAN,
        }
    }

    [CCode (cprefix = "SDL_Vulkan_", cheader_filename = "SDL2/SDL_vulkan.h")]
    namespace Vulkan {
        [CCode (cname = "SDL_Vulkan_LoadLibrary")]
        public int LoadLibrary (string? path);

        [CCode (cname = "SDL_Vulkan_GetVkGetInstanceProcAddr")]
        public void* GetVkGetInstanceProcAddr ();

        [CCode (cname = "SDL_Vulkan_UnloadLibrary")]
        public void UnloadLibrary ();

        [CCode (cname = "SDL_Vulkan_GetInstanceExtensions")]
        public bool GetInstanceExtensions (SDL.Video.Window window, out uint count, [CCode (array_length = false)] string[]? names);

        [CCode (cname = "SDL_Vulkan_CreateSurface")]
        public bool CreateSurface (SDL.Video.Window window, VkInstance instance, out VkSurfaceKHR surface);

        [CCode (cname = "SDL_Vulkan_GetDrawableSize")]
        public void GetDrawableSize (SDL.Video.Window window, out int w, out int h);
    }
}
