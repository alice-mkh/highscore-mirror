// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.TVSignal {
    COMPOSITE,
    SVIDEO,
    COMPONENT,
    RGB;

    public static TVSignal[] all () {
        return { COMPOSITE, SVIDEO, COMPONENT, RGB };
    }

    public static TVSignal? from_string (string str) {
        if (str == "composite")
            return COMPOSITE;
        if (str == "svideo")
            return SVIDEO;
        if (str == "component")
            return COMPONENT;
        if (str == "rgb")
            return RGB;
        return null;
    }

    public string to_string () {
        switch (this) {
            case COMPOSITE:
                return "composite";
            case SVIDEO:
                return "svideo";
            case COMPONENT:
                return "component";
            case RGB:
                return "rgb";
            default:
                assert_not_reached ();
        }
    }

    public string get_display_name () {
        switch (this) {
            case COMPOSITE:
                return _("Composite");
            case SVIDEO:
                return _("S-Video");
            case COMPONENT:
                return _("Component");
            case RGB:
                return _("RGB");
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
                    critical ("Unknown TV signal: %s", str);
                    value = COMPOSITE;
                } else {
                    value = (TVSignal) mode;
                }

                return true;
            },
            (value, variant_type, user_data) => {
                TVSignal mode;

                if (value.holds (Type.ENUM))
                    mode = (TVSignal) value.get_enum ();
                else if (value.holds (Type.UINT))
                    mode = (TVSignal) value.get_uint ();
                else if (value.holds (Type.INT))
                    mode = (TVSignal) value.get_int ();
                else
                    return "";

                return mode.to_string ();
            },
            null, null
        );
    }
}
