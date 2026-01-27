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

    private bool get_filter_has_settings (string filter) {
        var effective = get_effective_filter (UNKNOWN, filter);
        if (effective == null)
            return false;

        if (is_lcd_filter (filter))
            effective = "lcd-dummy";

        var desc = VideoFilterRegister.get_instance ().get_filter (effective);
        if (desc == null)
            return false;

        return desc.has_settings ();
    }

    public bool is_tv_filter (string name) {
        return name == "tv" || name == "tv-crt";
    }

    public bool is_crt_filter (string name) {
        // TODO make this more generic
        return name == "tv-crt" || name == "crt-cyclon";
    }

    public bool is_lcd_filter (string name) {
        switch (name) {
        case "lcd":
        case "lcd+unknown":
        case "lcd-game-boy-dmg":
        case "lcd-game-boy-pocket":
        case "lcd-game-boy-light":
        case "lcd-neo-geo-pocket":
        case "lcd-wonderswan":
        case "lcd-color":
        case "lcd-game-gear":
            return true;
        default:
            return false;
        }
    }

    public Variant create_tv_settings (
        TVSignal signal_type,
        double brightness,
        double contrast,
        double saturation,
        double sharpness,
        double tint
    ) {
        var builder = new VariantBuilder (new VariantType ("a{sv}"));

        builder.add ("{sv}", "SignalType", new Variant.string (signal_type.to_string ()));
        builder.add ("{sv}", "Brightness", new Variant.double (brightness));
        builder.add ("{sv}", "Contrast",   new Variant.double (contrast));
        builder.add ("{sv}", "Saturation", new Variant.double (saturation));
        builder.add ("{sv}", "Sharpness",  new Variant.double (sharpness));
        builder.add ("{sv}", "Tint",       new Variant.double (tint));

        return builder.end ();
    }

    public Variant create_lcd_settings (
        bool blur
    ) {
        var builder = new VariantBuilder (new VariantType ("a{sv}"));

        builder.add ("{sv}", "Blur", new Variant.boolean (blur));

        return builder.end ();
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
