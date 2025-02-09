// This file is part of Highscore. License: GPL-3.0-or-later

using Vulkan;

namespace Highscore.VulkanUtils {
    public extern VkPhysicalDevice find_physical_device (VkInstance instance);

    public extern (unowned string)[] get_instance_extensions (SDL.Video.Window window);
}
