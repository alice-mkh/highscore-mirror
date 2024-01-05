[GtkTemplate (ui = "/org/gnome/World/Highscore2/platforms/nintendo-ds/nintendo-ds-layout-switcher.ui")]
public class Highscore.NintendoDsLayoutSwitcher : Adw.Bin {
    public enum LayoutMode {
        VERTICAL,
        SIDE_BY_SIDE_LEFT,
        SIDE_BY_SIDE_RIGHT,
        SINGLE_SCREEN,
        SEPARATE_WINDOWS,
    }

    public LayoutMode layout_mode { get; set; }
    public bool show_bottom_screen { get; set; }
    public bool allow_rotation { get; set; }
    public bool rotate_clockwise { get; set; }

    [GtkChild]
    private unowned Gtk.Revealer extra_button_revealer;
    [GtkChild]
    private unowned Gtk.Stack extra_button_stack;
    [GtkChild]
    private unowned Gtk.Button screen_button;
    [GtkChild]
    private unowned Gtk.Button rotate_button;

    private Settings settings;

    construct {
        update_state ();

        notify["layout-mode"].connect (update_state);
        notify["allow-rotation"].connect (update_state);

        notify["show-bottom-screen"].connect (() => {
            if (show_bottom_screen)
                screen_button.add_css_class ("flipped");
            else
                screen_button.remove_css_class ("flipped");
        });

        settings = new Settings ("org.gnome.World.Highscore2.platforms.nintendo-ds");

        settings.bind_with_mapping (
            "layout-mode", this, "layout-mode", DEFAULT,
            (value, variant, user_data) => {
                var str = variant.get_string ();

                if (str == "vertical") {
                    value = LayoutMode.VERTICAL;
                } else if (str == "side-by-side-left") {
                    value = LayoutMode.SIDE_BY_SIDE_LEFT;
                } else if (str == "side-by-side-right") {
                    value = LayoutMode.SIDE_BY_SIDE_RIGHT;
                } else if (str == "single-screen") {
                    value = LayoutMode.SINGLE_SCREEN;
                } else if (str == "separate-windows") {
                    value = LayoutMode.SEPARATE_WINDOWS;
                } else {
                    critical ("Unknown layout mode: %s", str);
                    value = LayoutMode.VERTICAL;
                }

                return true;
            },
            (value, variant_type, user_data) => {
                switch (value.get_enum ()) {
                    case LayoutMode.VERTICAL:
                        return "vertical";
                    case LayoutMode.SIDE_BY_SIDE_LEFT:
                        return "side-by-side-left";
                    case LayoutMode.SIDE_BY_SIDE_RIGHT:
                        return "side-by-side-right";
                    case LayoutMode.SINGLE_SCREEN:
                        return "single-screen";
                    case LayoutMode.SEPARATE_WINDOWS:
                        return "separate-windows";
                    default:
                        assert_not_reached ();
                }
            },
            null, null
        );

        settings.bind ("show-bottom-screen", this, "show-bottom-screen", DEFAULT);
        settings.bind ("allow-rotation",     this, "allow-rotation",     DEFAULT);
        settings.bind ("rotate-clockwise",   this, "rotate-clockwise",   DEFAULT);
    }

    static construct {
        install_property_action ("ds.layout-mode", "layout-mode");
        install_property_action ("ds.toggle-screen", "show-bottom-screen");
        install_property_action ("ds.allow-rotation", "allow-rotation");
        install_property_action ("ds.rotate-clockwise", "rotate-clockwise");

        install_action ("ds.swap-screens", null, widget => {
            var switcher = widget as NintendoDsLayoutSwitcher;

            switcher.show_bottom_screen = !switcher.show_bottom_screen;
        });
    }

    private void update_state () {
        action_set_enabled ("ds.allow-rotation", layout_mode == VERTICAL);
        action_set_enabled ("ds.swap-screens", layout_mode == SEPARATE_WINDOWS);

        bool show_rotate = layout_mode == VERTICAL && allow_rotation;
        bool show_toggle = layout_mode == SINGLE_SCREEN;

        extra_button_revealer.reveal_child = show_toggle || show_rotate;
        if (show_toggle)
            extra_button_stack.visible_child = screen_button;
        else if (show_rotate)
            extra_button_stack.visible_child = rotate_button;
    }
}
