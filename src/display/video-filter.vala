// This file is part of Highscore. License: GPL-3.0+.

public enum Highscore.VideoFilter {
    SHARP,
    SMOOTH;

    public string to_string () {
        switch (this) {
            case SHARP:
                return "sharp";
            case SMOOTH:
                return "smooth";
            default:
                assert_not_reached ();
        }
    }

    public static VideoFilter? from_string (string str) {
        if (str == "sharp")
            return SHARP;
        if (str == "smooth")
            return SMOOTH;

        return null;
    }

    public string get_display_name () {
        switch (this) {
            case SHARP:
                return _("Sharp");
            case SMOOTH:
                return _("Smooth");
            default:
                assert_not_reached ();
        }
    }

    public static void bind_settings (
        Settings settings,
        string key,
        Object obj,
        string prop,
        SettingsBindFlags flags
    ) {
        settings.bind_with_mapping (
            key, obj, prop, flags,
            (value, variant, user_data) => {
                var str = variant.get_string ();
                var mode = from_string (str);

                if (mode == null) {
                    critical ("Unknown video filter: %s", str);
                    value = SHARP;
                } else {
                    value = (VideoFilter) mode;
                }

                return true;
            },
            (value, variant_type, user_data) => {
                var mode = (VideoFilter) value.get_enum ();
                return mode.to_string ();
            },
            null, null
        );
    }
}
