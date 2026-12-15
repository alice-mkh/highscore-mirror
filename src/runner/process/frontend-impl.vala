// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.FrontendImpl : Object, Hs.Frontend {
    private weak Runner runner;

    public FrontendImpl (Runner runner) {
        this.runner = runner;
    }

    public void play_samples (int16[] samples) {
        runner.play_samples (samples);
    }

    public void rumble (uint player, double strong_magnitude, double weak_magnitude, uint16 milliseconds) {
        runner.rumble (player, strong_magnitude, weak_magnitude, milliseconds);
    }

    public Hs.SoftwareContext create_software_context (uint width, uint height, Hs.PixelFormat format) {
        var renderer = new SoftwareRenderer (
            runner.get_video_buffers (), width, height, format
        );

        runner.set_renderer (renderer);
        runner.set_dmabuf (null);

        return renderer;
    }

    public Hs.GLContext create_gl_context (
        Hs.GLAPI api,
        int major_version,
        int minor_version,
        Hs.GLFlags flags
    ) {
        var renderer = new OpenGLRenderer (
            runner.get_video_buffers (), api, major_version, minor_version, flags
        );

        renderer.set_dmabuf.connect (set_dmabuf_cb);

        runner.set_renderer (renderer);
        return renderer;
    }

    private void set_dmabuf_cb (Dmabuf[]? dmabufs) {
        runner.set_dmabuf (dmabufs);
    }

    public float get_colorburst_offset () {
        if (runner.state_colorburst != null)
            return (float) runner.state_colorburst.field_offset;

        var renderer = runner.get_renderer ();

        if (likely (renderer != null))
            return (float) renderer.get_colorburst ().field_offset;

        return 0;
    }

    public string get_cache_path () {
        return Path.build_filename (
            Environment.get_user_cache_dir (),
            "highscore",
            runner.core.descriptor.id,
            null
        );
    }

    public void log (Hs.LogLevel level, string message) {
        LogLevelFlags flags;

        switch (level) {
            case DEBUG:
                flags = LEVEL_DEBUG;
                break;
            case INFO:
                flags = LEVEL_INFO;
                break;
            case MESSAGE:
                flags = LEVEL_MESSAGE;
                break;
            case WARNING:
                flags = LEVEL_WARNING;
                break;
            case CRITICAL:
                flags = LEVEL_CRITICAL;
                break;
            default:
                assert_not_reached ();
        }

        log_structured (runner.core.descriptor.name, flags, "MESSAGE", message);
    }

    public void power_off () {
        runner.power_off ();
    }
}
