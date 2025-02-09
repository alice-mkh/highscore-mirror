// This file is part of Highscore. License: GPL-3.0-or-later

using Vulkan;

public class Highscore.VulkanRenderer : Object, Hs.VulkanContext, Renderer {
    public signal void set_dmabuf (Dmabuf? dmabuf);

    private SharedVideoBuffer buffer;

    private uint32 version;

    private int width;
    private int height;

    private SDL.Video.Window? window;
    private VkSurfaceKHR surface;
    private string[] instance_extensions;

    private bool realized;

    public VulkanRenderer (SharedVideoBuffer buffer, uint32 version) {
        this.buffer = buffer;
        this.version = version;

        SDL.init_subsystem (SDL.InitFlag.VIDEO);
        SDLExt.Vulkan.LoadLibrary (null);

        width = 1;
        height = 1;

        window = new SDL.Video.Window (
            "Highscore Vulkan renderer",
            0, 0, width, height,
            SDLExt.Video.WindowFlags.VULKAN |
//            SDL.Video.WindowFlags.HIDDEN |
            SDL.Video.WindowFlags.BORDERLESS
        );

        instance_extensions = VulkanUtils.get_instance_extensions (window);
    }

    public bool realize (void* instance) throws Error {
        if (realized)
            return true;

        if (!SDLExt.Vulkan.CreateSurface (window, (VkInstance) instance, out surface)) {
            unrealize ();

            throw new Hs.VulkanContextError.INTERNAL_ERROR (
                "Failed to create surface"
            );
        }

        realized = true;

        return true;
    }

    public void unrealize () {
        instance_extensions = null;

        window.destroy ();
        window = null;
        SDLExt.Vulkan.UnloadLibrary ();
        SDL.quit_subsystem (SDL.InitFlag.VIDEO);

        realized = false;
    }

    public void* get_surface () {
        return (void*) surface;
    }

    public (unowned string)[] get_instance_extensions () {
        return instance_extensions;
    }

    public void set_size (uint width, uint height) {
        this.width = (int) width;
        this.height = (int) height;

        window.set_size (this.width, this.height);

        buffer.lock ();
        buffer.resize (height * width * 4);
        buffer.unlock ();
    }

    // Frontend functions

    public void start_frame () {
    }

    public bool end_frame () {
        Hs.Rectangle area = { 0, 0, width, height };
        buffer.lock ();
        buffer.set_frame_data (R8G8B8X8, area, width * 4, false);
        buffer.unlock ();

        return true;
    }
}
