// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.DeinterlacingMode {
    WEAVE,
    BOB,
    LINEAR,
    MEAN,
    BLEND,
    ODD_ONLY,
    EVEN_ONLY;

    public static DeinterlacingMode[] all () {
        return { BOB, WEAVE, BLEND, ODD_ONLY, EVEN_ONLY };
    }

    public static DeinterlacingMode? from_string (string str) {
        if (str == "weave")
            return WEAVE;
        if (str == "bob")
            return BOB;
        if (str == "linear")
            return LINEAR;
        if (str == "mean")
            return MEAN;
        if (str == "blend")
            return BLEND;
        if (str == "odd-only")
            return ODD_ONLY;
        if (str == "even-only")
            return EVEN_ONLY;
        return null;
    }

    public string to_string () {
        switch (this) {
            case WEAVE:
                return "weave";
            case BOB:
                return "bob";
            case LINEAR:
                return "linear";
            case MEAN:
                return "mean";
            case BLEND:
                return "blend";
            case ODD_ONLY:
                return "odd-only";
            case EVEN_ONLY:
                return "even-only";
            default:
                assert_not_reached ();
        }
    }

    public string get_display_name () {
        switch (this) {
            case WEAVE:
                return _("Weave");
            case BOB:
                return _("Bob");
            case LINEAR:
                return _("Linear");
            case MEAN:
                return _("Mean");
            case BLEND:
                return _("Blend");
            case ODD_ONLY:
                return _("Top Only");
            case EVEN_ONLY:
                return _("Bottom Only");
            default:
                assert_not_reached ();
        }
    }

    public float get_height () {
        switch (this) {
            case BOB:
            case MEAN:
            case ODD_ONLY:
            case EVEN_ONLY:
                return 0.5f;
            case WEAVE:
            case LINEAR:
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
