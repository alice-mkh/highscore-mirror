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

        if (name == "tv")
            return "composite";

        if (name == "tv-crt")
            return "crt-composite";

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
        return name == "crt" || name == "crt-composite" || name == "tv-crt";
    }

    public HashTable<string, VideoFilterUniform> create_tv_settings (
        VideoFilterDescription desc,
        TVSignal signal_type,
        double brightness,
        double contrast,
        double saturation,
        double sharpness,
        double tint
    ) {
        var ret = new HashTable<string, VideoFilterUniform> (str_hash, str_equal);

        var setting = desc.get_setting ("signal");
        assert (setting != null);
        ret[setting.name] = new VideoFilterUniform.int (setting.uniform, signal_type);

        setting = desc.get_setting ("brightness");
        assert (setting != null);
        ret[setting.name] = new VideoFilterUniform.float (setting.uniform, (float) brightness);

        setting = desc.get_setting ("contrast");
        assert (setting != null);
        ret[setting.name] = new VideoFilterUniform.float (setting.uniform, (float) contrast);

        setting = desc.get_setting ("saturation");
        assert (setting != null);
        ret[setting.name] = new VideoFilterUniform.float (setting.uniform, (float) saturation);

        setting = desc.get_setting ("sharpness");
        assert (setting != null);
        ret[setting.name] = new VideoFilterUniform.float (setting.uniform, (float) sharpness);

        setting = desc.get_setting ("tint");
        assert (setting != null);
        ret[setting.name] = new VideoFilterUniform.float (setting.uniform, (float) tint);

        return ret;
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
        // Adapted from CRT-Cyclon shader
        // See warp() in data/filters/shared/crt-cyclon/crt-cyclon.fs
        const float TV_ASPECT_RATIO = 4.0f / 3.0f;
        const float WARP_X = 0.01f;
        const float WARP_Y = 0.02f;

        Graphene.Vec2 coords = {}, vec = {}, letterboxing = {}, overscan_multiplier = {};

        coords.init (x, y);

        if (aspect_ratio > TV_ASPECT_RATIO)
            letterboxing.init (1, TV_ASPECT_RATIO / aspect_ratio);
        else
            letterboxing.init (aspect_ratio / TV_ASPECT_RATIO, 1);

        overscan_multiplier.init (
            1 - (overscan.left + overscan.right) / width,
            1 - (overscan.top + overscan.bottom) / height
        );

        letterboxing = letterboxing.multiply (overscan_multiplier);

        coords = coords.scale (2);
        coords = coords.subtract (Graphene.Vec2.one ());
        coords = coords.multiply (letterboxing);

        vec.init (
            1 + coords.get_y () * coords.get_y () * WARP_X,
            1 + coords.get_x () * coords.get_x () * WARP_Y
        );
        coords = coords.multiply (vec);

        coords = coords.divide (letterboxing);
        coords = coords.add (Graphene.Vec2.one ());
        coords = coords.scale (0.5f);

        out_x = coords.get_x ();
        out_y = coords.get_y ();
    }
}
