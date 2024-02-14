// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoy.RunnerDelegate : Highscore.RunnerDelegate {
    private static Graphene.Vec3[] source_palette = {
        ColorUtils.rgb_to_vec3 (0xFFFFFF),
        ColorUtils.rgb_to_vec3 (0xC6C6C6),
        ColorUtils.rgb_to_vec3 (0x848484),
        ColorUtils.rgb_to_vec3 (0x424242),

        ColorUtils.rgb_to_vec3 (0xFF0000),
        ColorUtils.rgb_to_vec3 (0xC60000),
        ColorUtils.rgb_to_vec3 (0x840000),
        ColorUtils.rgb_to_vec3 (0x420000),

        ColorUtils.rgb_to_vec3 (0x00FF00),
        ColorUtils.rgb_to_vec3 (0x00C600),
        ColorUtils.rgb_to_vec3 (0x008400),
        ColorUtils.rgb_to_vec3 (0x004200),
    };

    private Hs.GameBoyModel model;

    public bool has_palettes { get; private set; }
    public string palette { get; set; }
    public bool sgb_border { get; set; }

    private Settings settings;

    private Graphene.Vec3 shader_colors[12];

    construct {
        notify["palette"].connect (() => {
            var proxy = runner.platform_proxy as Proxy;
            var metadata = runner.game.metadata as Metadata;

            var colors = parse_palette_with_overrides (metadata, palette);

            for (int i = 0; i < colors.length; i++) {
                var vec = ColorUtils.rgb_to_vec3 (colors[i]);

                shader_colors[i] = vec;

                if (colors.length == 4) {
                    shader_colors[i + 4] = vec;
                    shader_colors[i + 8] = vec;
                }
            }

            runner.redraw (true);
        });
        notify["has-palettes"].connect (() => {
            if (has_palettes)
                settings.bind ("palette", this, "palette", DEFAULT);
            else
                Settings.unbind (this, "palette");
        });
        notify["sgb-border"].connect (() => {
            var proxy = runner.platform_proxy as Proxy;

            if (proxy != null)
                proxy.set_show_sgb_borders.begin (sgb_border);
        });

        settings = new GameSettings (runner.game).get_platform ();

        if (settings.get_user_value ("model") == null) {
            var model = Model.get_auto_for_game (runner.game);
            settings.set_string ("model", Model.to_string (model));
        }

        settings.bind ("sgb-border", this, "sgb-border", DEFAULT);
    }

    private static int[] parse_palette_with_overrides (Metadata metadata, string str) {
        if (str == "gbc-special") {
            var palette = metadata.get_special_gbc_palette ();

            if (palette == null)
                palette = Palette.DEFAULT_GBC_PALETTE.get_palette ();

            return palette.get_colors ();
        }

        if (str == "sgb-special") {
            var palette = metadata.get_special_sgb_palette ();

            if (palette == null)
                palette = Palette.DEFAULT_SGB_PALETTE;

            return palette.get_colors ();
        }

        int[] colors;
        Palette.parse (str, out colors);

        return colors;
    }

    public override async void after_load () throws Error {
        var proxy = runner.platform_proxy as Proxy;

        proxy.set_show_sgb_borders.begin (sgb_border);
    }

    public override async void before_reset () throws Error {
        var proxy = runner.platform_proxy as Proxy;

        var settings = new GameSettings (runner.game).get_platform ();
        bool model_set = settings.get_user_value ("model") != null;

        if (model_set) {
            var model_str = settings.get_string ("model");
            model = Model.from_string (model_str);
        } else {
            model = Model.get_auto_for_game (runner.game);
        }

        yield update_palette ();
        yield proxy.set_model (model);
    }

    public override async void save_state (KeyFile metadata) throws Error {
        metadata.set_string ("Game Boy", "Model", Model.to_string (model));
    }

    public override async void load_state (KeyFile metadata) throws Error {
        var proxy = runner.platform_proxy as Proxy;
        var model_str = metadata.get_string ("Game Boy", "Model");

        model = Model.from_string (model_str);

        yield update_palette ();
        yield proxy.set_model (model);
    }

    public override void setup_shader (GLShader shader, int screen_id) {
        shader.set_uniform_bool ("u_recolor", has_palettes);
        shader.set_uniform_vec3_array ("u_sourcePalette", source_palette);
        shader.set_uniform_vec3_array ("u_targetPalette", shader_colors);
    }

    public override Gtk.Widget? create_header_widget () {
        var metadata = runner.game.metadata as Metadata;
        var switcher = new PaletteSwitcher (metadata);

        bind_property ("has-palettes", switcher, "visible", SYNC_CREATE);
        bind_property ("palette", switcher, "palette", SYNC_CREATE | BIDIRECTIONAL);

        return switcher;
    }

    private async void update_palette () throws Error {
        var proxy = runner.platform_proxy as Proxy;
        var metadata = runner.game.metadata as Metadata;

        switch (model) {
            case GAME_BOY:
            case GAME_BOY_POCKET:
                var gbc_palette = metadata.get_special_gbc_palette ();
                var sgb_palette = metadata.get_special_sgb_palette ();

                if (settings.get_user_value ("palette") == null) {
                    if (gbc_palette != null)
                        settings.set_string ("palette", "gbc-special");
                    else if (sgb_palette != null)
                        settings.set_string ("palette", "sgb-special");
                    else
                        settings.set_string ("palette", "grayscale");
                }

                has_palettes = true;

                int[] colors = {};

                foreach (var vec in source_palette)
                    colors += ColorUtils.vec3_to_rgb (vec);

                proxy.set_palette.begin (colors);

                break;
            case GAME_BOY_COLOR:
            case GAME_BOY_ADVANCE:
                yield proxy.set_palette (
                    Palette.DEFAULT_GBC_PALETTE.get_colors ()
                );

                has_palettes = false;

                break;
            case SUPER_GAME_BOY:
            case SUPER_GAME_BOY_2:
                var sgb_palette = metadata.get_special_sgb_palette ();
                if (sgb_palette == null)
                    sgb_palette = Palette.DEFAULT_SGB_PALETTE;

                yield proxy.set_palette (sgb_palette.get_colors ());

                has_palettes = false;

                break;
            default:
                assert_not_reached ();
        }
    }
}
