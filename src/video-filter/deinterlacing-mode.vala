// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.DeinterlacingMode {
    BOB,
    WEAVE,
    BLEND;

    public static DeinterlacingMode[] all () {
        return { BOB, WEAVE, BLEND };
    }

    public static DeinterlacingMode? from_string (string str) {
        if (str == "bob")
            return BOB;
        if (str == "weave")
            return WEAVE;
        if (str == "blend")
            return BLEND;
        return null;
    }

    public string to_string () {
        switch (this) {
            case BOB:
                return "bob";
            case WEAVE:
                return "weave";
            case BLEND:
                return "blend";
            default:
                assert_not_reached ();
        }
    }

    public string get_display_name () {
        switch (this) {
            case BOB:
                return _("Bob");
            case WEAVE:
                return _("Weave");
            case BLEND:
                return _("Blend");
            default:
                assert_not_reached ();
        }
    }

    public float get_height () {
        switch (this) {
            case BOB:
                return 0.5f;
            case WEAVE:
                return 1.0f;
            case BLEND:
                return 2.0f;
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
                    critical ("Unknown deinterlacing mode: %s", str);
                    value = BLEND;
                } else {
                    value = (DeinterlacingMode) mode;
                }

                return true;
            },
            (value, variant_type, user_data) => {
                DeinterlacingMode mode;

                if (value.holds (Type.ENUM))
                    mode = (DeinterlacingMode) value.get_enum ();
                else if (value.holds (Type.UINT))
                    mode = (DeinterlacingMode) value.get_uint ();
                else if (value.holds (Type.INT))
                    mode = (DeinterlacingMode) value.get_int ();
                else
                    return "";

                return mode.to_string ();
            },
            null, null
        );
    }
}
