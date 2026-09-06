// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Nintendo64.EmulationMode {
    internal static Hs.Nintendo64EmulationMode? from_string (string value) {
        if (value == "hle")
            return HLE;

        if (value == "lle")
            return LLE;

        return null;
    }

    internal string to_string (Hs.Nintendo64EmulationMode mode) {
        switch (mode) {
            case HLE:
                return "hle";
            case LLE:
                return "lle";
            default:
                assert_not_reached ();
        }
    }

    internal string to_display_name (Hs.Nintendo64EmulationMode mode) {
        switch (mode) {
            case HLE:
                return _("Performance");
            case LLE:
                return _("Accuracy");
            default:
                assert_not_reached ();
        }
    }

    internal static void bind_settings (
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
                    critical ("Unknown emulation mode: %s", str);
                    value = Hs.Nintendo64EmulationMode.HLE;
                } else {
                    value = (Hs.Nintendo64EmulationMode) mode;
                }

                return true;
            },
            (value, variant_type, user_data) => {
                Hs.Nintendo64EmulationMode mode;

                if (value.holds (Type.ENUM))
                    mode = (Hs.Nintendo64EmulationMode) value.get_enum ();
                else if (value.holds (Type.UINT))
                    mode = (Hs.Nintendo64EmulationMode) value.get_uint ();
                else if (value.holds (Type.INT))
                    mode = (Hs.Nintendo64EmulationMode) value.get_int ();
                else
                    return "";

                return to_string (mode);
            },
            null, null
        );
    }
}
