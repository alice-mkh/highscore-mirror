// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.VideoFilterUtils {
    public string? get_effective_filter (VideoFilterPlatform platform, string name) {
        if (name == "antialiased")
            return "aann";

        if (name == "sharp")
            return "nearest";

        if (name == "blurry")
            return "bicubic";

        if (name == "smooth")
            return "xbrz";

        if (name == "lcd")
            return platform.get_lcd_filter () ?? "aann";

        return name;
    }

    public bool is_tv_filter (string name) {
        // TODO make this more generic
        return name == "tv" || name == "tv-crt";
    }

    public bool is_crt_filter (string name) {
        // TODO make this more generic
        return name == "tv-crt" || name == "crt-cyclon";
    }

    public void apply_tv_settings (
        VideoFilter filter,
        TVSignal signal_type,
        double brightness,
        double contrast,
        double saturation,
        double sharpness,
        double tint
    ) {
        var desc = filter.description;

        var setting = desc.get_setting ("signal");
        assert (setting != null);
        filter.set_setting (
            setting.name,
            new VideoFilterUniform.int (setting.uniform, signal_type)
        );

        setting = desc.get_setting ("brightness");
        assert (setting != null);
        filter.set_setting (
            setting.name,
            new VideoFilterUniform.float (setting.uniform, (float) brightness)
        );

        setting = desc.get_setting ("contrast");
        assert (setting != null);
        filter.set_setting (
            setting.name,
            new VideoFilterUniform.float (setting.uniform, (float) contrast)
        );

        setting = desc.get_setting ("saturation");
        assert (setting != null);
        filter.set_setting (
            setting.name,
            new VideoFilterUniform.float (setting.uniform, (float) saturation)
        );

        setting = desc.get_setting ("sharpness");
        assert (setting != null);
        filter.set_setting (
            setting.name,
            new VideoFilterUniform.float (setting.uniform, (float) sharpness)
        );

        setting = desc.get_setting ("tint");
        assert (setting != null);
        filter.set_setting (
            setting.name,
            new VideoFilterUniform.float (setting.uniform, (float) tint)
        );
    }

    public void warp_pointer_crt (
        float width,
        float height,
        float aspect_ratio,
        Hs.Border overscan,
        float x,
        float y,
        out float out_x,
        out float out_y
    ) {
        // Adapted from CRT-Hyllian
        // See h_warp() in data/filters/crt-hyllian/blur-glow-mask-geom.fs
        // License: MIT

        const float CURVATURE_RADIUS = 5.0f;

        float r2 = CURVATURE_RADIUS * CURVATURE_RADIUS;
        float max_x = Math.sqrtf ((r2 - 2.0f) / (r2 - 1.0f));
        float max_y = 1.0f;

        x = 2.0f * x - 1.0f;
        y = 2.0f * y - 1.0f;

        x *= Math.sqrtf ((r2 - x * x) / (r2 - 2.0f * x * x)) * max_x;
        y *= Math.sqrtf ((r2 - x * x) / (r2 - 2.0f * x * x)) * max_y;

        out_x = x * 0.5f + 0.5f;
        out_y = y * 0.5f + 0.5f;
    }
}
