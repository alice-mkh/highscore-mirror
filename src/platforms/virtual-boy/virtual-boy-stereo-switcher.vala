[GtkTemplate (ui = "/org/gnome/World/Highscore2/platforms/virtual-boy/virtual-boy-stereo-switcher.ui")]
public class Highscore.VirtualBoy.StereoSwitcher : Adw.Bin {
    public enum StereoMode {
        LEFT_ONLY,
        RIGHT_ONLY,
        RED_BLUE,
        RED_CYAN,
        SIDE_BY_SIDE,
    }

    public StereoMode stereo_mode { get; set; }
    public bool gray_colors { get; set; }

    private Settings settings;

    construct {
        notify["stereo-mode"].connect (() => {
            action_set_enabled (
                "vb.gray-colors",
                stereo_mode == LEFT_ONLY ||
                stereo_mode == RIGHT_ONLY ||
                stereo_mode == SIDE_BY_SIDE
            );
        });

        settings = new Settings ("org.gnome.World.Highscore2.platforms.virtual-boy");

        settings.bind_with_mapping (
            "stereo-mode", this, "stereo-mode", DEFAULT,
            (value, variant, user_data) => {
                var str = variant.get_string ();

                if (str == "left-only") {
                    value = StereoMode.LEFT_ONLY;
                } else if (str == "right-only") {
                    value = StereoMode.RIGHT_ONLY;
                } else if (str == "red-blue") {
                    value = StereoMode.RED_BLUE;
                } else if (str == "red-cyan") {
                    value = StereoMode.RED_CYAN;
                } else if (str == "side-by-side") {
                    value = StereoMode.SIDE_BY_SIDE;
                } else {
                    critical ("Unknown stereo mode: %s", str);
                    value = StereoMode.LEFT_ONLY;
                }

                return true;
            },
            (value, variant_type, user_data) => {
                switch (value.get_enum ()) {
                    case StereoMode.LEFT_ONLY:
                        return "left-only";
                    case StereoMode.RIGHT_ONLY:
                        return "right-only";
                    case StereoMode.RED_BLUE:
                        return "red-blue";
                    case StereoMode.RED_CYAN:
                        return "red-cyan";
                    case StereoMode.SIDE_BY_SIDE:
                        return "side-by-side";
                    default:
                        assert_not_reached ();
                }
            },
            null, null
        );

        settings.bind ("gray-colors", this, "gray-colors", DEFAULT);
    }

    static construct {
        install_property_action ("vb.stereo-mode", "stereo-mode");
        install_property_action ("vb.gray-colors", "gray-colors");
    }
}
