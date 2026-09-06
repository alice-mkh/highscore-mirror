// This file is part of Highscore. License: GPL-3.0-or-later

internal enum Highscore.PlayStation.AnalogMode {
    AUTO,
    DIGITAL,
    ANALOG;

    public static AnalogMode? from_string (string str) {
        if (str == "auto")
            return AUTO;
        if (str == "digital")
            return DIGITAL;
        if (str == "analog")
            return ANALOG;
        return null;
    }

    public string to_string () {
        switch (this) {
            case AUTO:
                return "auto";
            case DIGITAL:
                return "digital";
            case ANALOG:
                return "analog";
            default:
                assert_not_reached ();
        }
    }

    public string get_display_name () {
        switch (this) {
            case AUTO:
                return _("Automatic");
            case DIGITAL:
                return _("Digital");
            case ANALOG:
                return _("Analog");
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
                var type = from_string (str);

                if (type == null) {
                    critical ("Unknown analog mode type: %s", str);
                    value = AUTO;
                } else {
                    value = (AnalogMode) type;
                }

                return true;
            },
            (value, variant_type, user_data) => {
                AnalogMode type;

                if (value.holds (Type.ENUM))
                    type = (AnalogMode) value.get_enum ();
                else if (value.holds (Type.UINT))
                    type = (AnalogMode) value.get_uint ();
                else if (value.holds (Type.INT))
                    type = (AnalogMode) value.get_int ();
                else
                    return "";

                return type.to_string ();
            },
            null, null
        );
    }
}
