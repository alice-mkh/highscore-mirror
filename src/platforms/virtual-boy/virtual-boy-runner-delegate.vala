// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.VirtualBoy.RunnerDelegate : Highscore.RunnerDelegate {
    public StereoMode stereo_mode { get; set; }
    public bool gray_colors { get; set; }

    private Settings settings;

    construct {
        notify["stereo-mode"].connect (() => {
            update_layout ();
            runner.redraw ();
        });
        notify["gray-colors"].connect (() => {
            runner.redraw ();
        });

        var left_screen  = new Screen (0, {{ 0, 0 }, { 1, 1 }});
        left_screen.set_snapshot_func ((snapshot, texture, filter, rect) => {
            snapshot_screen (snapshot, texture, filter, rect, false);
        });

        var right_screen = new Screen (1, {{ 0, 0 }, { 1, 1 }});
        right_screen.set_snapshot_func ((snapshot, texture, filter, rect) => {
            snapshot_screen (snapshot, texture, filter, rect, true);
        });

        runner.set_screens ({ left_screen, right_screen });

        update_layout ();

        settings = new Settings ("org.gnome.World.Highscore2.platforms.virtual-boy");

        settings.bind_with_mapping (
            "stereo-mode", this, "stereo-mode", DEFAULT,
            (value, variant, user_data) => {
                var str = variant.get_string ();
                var mode = StereoMode.from_string (str);

                if (mode == null) {
                    critical ("Unknown stereo mode: %s", str);
                    value = StereoMode.LEFT_ONLY;
                } else {
                    value = (StereoMode) mode;
                }

                return true;
            },
            (value, variant_type, user_data) => {
                var mode = (StereoMode) value.get_enum ();
                return mode.to_string ();
            },
            null, null
        );

        settings.bind ("gray-colors", this, "gray-colors", DEFAULT);
    }

    private void update_layout () {
        ScreenLayout layout;

        if (stereo_mode == SIDE_BY_SIDE)
            layout = new HorizontalLayout ();
        else
            layout = new SingleLayout (0);

        runner.set_screen_layout (layout, false);
    }

    private void snapshot_screen (
        Gtk.Snapshot snapshot,
        Gdk.Texture texture,
        Gsk.ScalingFilter filter,
        Graphene.Rect rect,
        bool right_screen
    ) {
        Graphene.Vec4 vec = {};

        float r = 1;
        float g = gray_colors ? 1 : 0;
        float b = gray_colors ? 1 : 0;

        vec.init_from_float ({ 0, 0, 0, 1 });

        float r1 = 0, g1 = 0, b1 = 0, r2 = 0, g2 = 0, b2 = 0;
        Graphene.Matrix matrix = {};
        if (stereo_mode == LEFT_ONLY) {
            r1 = r;
            g1 = g;
            b1 = b;
        } else if (stereo_mode == RIGHT_ONLY) {
            r2 = r;
            g2 = g;
            b2 = b;
        } else if (stereo_mode == RED_BLUE) {
            r1 = 1;
            b2 = 1;
        } else if (stereo_mode == RED_CYAN) {
            r1 = 1;
            g2 = 1;
            b2 = 1;
       } else {
            if (right_screen) {
                r2 = r;
                g2 = g;
                b2 = b;
            } else {
                r1 = r;
                g1 = g;
                b1 = b;
            }
        }

        matrix.init_from_float ({
            r1, g1, b1, 0,
            0,  0,  0,  0,
            r2, g2, b2, 0,
            0,  0,  0,  1,
        });

        snapshot.push_color_matrix (matrix, vec);
        snapshot.append_scaled_texture (texture, filter, rect);
        snapshot.pop ();
    }

    public override Gtk.Widget? create_header_widget () {
        var switcher = new StereoSwitcher ();

        bind_property ("stereo-mode", switcher, "stereo-mode", SYNC_CREATE | BIDIRECTIONAL);
        bind_property ("gray-colors", switcher, "gray-colors", SYNC_CREATE | BIDIRECTIONAL);

        return switcher;
    }
}
