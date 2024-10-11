// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.TVMode {
    SVIDEO,
    COMPOSITE,
    MONOCHROME;

    public string get_ntsc_type () {
        switch (this) {
            case SVIDEO:
                return "svideo";
            case COMPOSITE:
                return "composite";
            case MONOCHROME:
                return "monochrome";
            default:
                assert_not_reached ();
        }
    }

    public string get_pal_type () {
        switch (this) {
            case SVIDEO:
            case COMPOSITE:
                return "";
            case MONOCHROME:
                return "monochrome";
            default:
                assert_not_reached ();
        }
    }

    public string get_display_name () {
        switch (this) {
            case SVIDEO:
                return _("S-Video");
            case COMPOSITE:
                return _("Composite");
            case MONOCHROME:
                return _("Black & White");
            default:
                assert_not_reached ();
        }
    }

    public string to_string () {
        switch (this) {
            case SVIDEO:
                return "svideo";
            case COMPOSITE:
                return "composite";
            case MONOCHROME:
                return "monochrome";
            default:
                assert_not_reached ();
        }
    }

    public static TVMode from_string (string str) {
        if (str == "svideo")
            return SVIDEO;
        if (str == "composite")
            return COMPOSITE;
        if (str == "monochrome")
            return MONOCHROME;

        critical ("Unknown TV mode: %s", str);
        return SVIDEO;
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
                value = from_string (str);

                return true;
            },
            (value, variant_type, user_data) => {
                var mode = (TVMode) value.get_enum ();
                return mode.to_string ();
            },
            null, null
        );
    }
}
