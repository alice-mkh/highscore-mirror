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

        var desc = VideoFilterRegistry.get_instance ().get_filter (effective);
        if (desc == null)
            return false;

        return desc.has_settings ();
    }

    public bool is_tv_filter (string name) {
        return name == "tv" || name == "tv-crt";
    }

    public string[] get_tv_filter_names () {
        return { "tv", "tv-crt" };
    }

    public bool is_crt_filter (string name) {
        // TODO make this more generic
        return name == "tv-crt" || name == "crt-cyclon";
    }

    public Variant create_tv_settings (
        bool is_crt,
        TVSignal signal_type,
        bool comb_filter,
        double brightness,
        double contrast,
        double saturation,
        double sharpness,
        double tint,
        double noise,
        CRTMask mask,
        double line_weight,
        double blending
    ) {
        var builder = new VariantBuilder (new VariantType ("a{sv}"));

        builder.add ("{sv}", "SignalType", new Variant.string (signal_type.to_string ()));
        builder.add ("{sv}", "CombFilter", new Variant.boolean (comb_filter));
        builder.add ("{sv}", "Brightness", new Variant.double (brightness));
        builder.add ("{sv}", "Contrast",   new Variant.double (contrast));
        builder.add ("{sv}", "Saturation", new Variant.double (saturation));
        builder.add ("{sv}", "Sharpness",  new Variant.double (sharpness));
        builder.add ("{sv}", "Tint",       new Variant.double (tint));
        builder.add ("{sv}", "Noise",      new Variant.double (noise));
        builder.add ("{sv}", "Mask",       new Variant.string (mask.to_string ()));
        builder.add ("{sv}", "LineWeight", new Variant.double (line_weight));
        builder.add ("{sv}", "Blending",   new Variant.double (blending));

        return builder.end ();
    }
}
