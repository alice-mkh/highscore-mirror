// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.VirtualBoy.ScreenSet : Highscore.ScreenSet {
    public const int LEFT_ID = 0;
    public const int RIGHT_ID = 1;

    public StereoMode stereo_mode { get; set; }
    public bool gray_colors { get; set; }

    private Settings settings;

    public ScreenSet (Mode mode, Game game, Runner? runner, Snapshot? snapshot) {
        Object (mode: mode, game: game, runner: runner, snapshot: snapshot);
    }

    construct {
        notify["stereo-mode"].connect (() => update_layout ());
        notify["gray-colors"].connect (() => filter_changed ());

        update_layout ();

        var platform = PlatformRegistry.get_instance ().get_platform (VIRTUAL_BOY);
        settings = platform.get_settings ();

        StereoMode.bind_settings (
            settings, "stereo-mode", this, "stereo-mode", GET
        );

        settings.bind ("gray-colors", this, "gray-colors", GET);
    }

    private void update_layout () {
        if (stereo_mode == SIDE_BY_SIDE)
            layout = new HorizontalLayout ();
        else
            layout = new SingleLayout (LEFT_ID);

        layout_changed (false);
        filter_changed ();
    }

    public override Screen[] get_screens () {
        var left_screen  = new Screen (LEFT_ID,  {{ 0, 0 }, { 1, 1 }});
        var right_screen = new Screen (RIGHT_ID, {{ 0, 0 }, { 1, 1 }});

        return ({ left_screen, right_screen });
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/virtual-boy/virtual-boy.glsl";
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        Graphene.Vec3 left = {}, right = {};

        Graphene.Vec3 base_color = {};
        base_color.init (
            1, gray_colors ? 1 : 0, gray_colors ? 1 : 0
        );

        if (stereo_mode == LEFT_ONLY) {
            left = base_color;
            right = Graphene.Vec3.zero ();
        } else if (stereo_mode == RIGHT_ONLY) {
            left = Graphene.Vec3.zero ();
            right = base_color;
        } else if (stereo_mode == RED_BLUE) {
            left.init (1, 0, 0);
            right.init (0, 0, 1);
        } else if (stereo_mode == RED_CYAN) {
            left.init (1, 0, 0);
            right.init (0, 1, 1);
       } else {
            if (screen_id == ScreenSet.RIGHT_ID) {
                left = Graphene.Vec3.zero ();
                right = base_color;
            } else {
                left = base_color;
                right = Graphene.Vec3.zero ();
            }
        }

        shader.set_uniform_vec3 ("u_leftColor", left);
        shader.set_uniform_vec3 ("u_rightColor", right);
    }
}
