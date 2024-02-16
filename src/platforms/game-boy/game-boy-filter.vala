// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoy.Filter : PlatformFilter {
    public static Graphene.Vec3[] source_palette = {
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

    public string palette { get; set; }
    public bool has_palettes { get; set; }

    private Settings settings;
    private Graphene.Vec3 shader_colors[12];

    construct {
        settings = new GameSettings (game).get_platform ();

        notify["palette"].connect (() => {
            var metadata = game.metadata as Metadata;
            var colors = parse_palette_with_overrides (metadata, palette);

            for (int i = 0; i < colors.length; i++) {
                var vec = ColorUtils.rgb_to_vec3 (colors[i]);

                shader_colors[i] = vec;

                if (colors.length == 4) {
                    shader_colors[i + 4] = vec;
                    shader_colors[i + 8] = vec;
                }
            }

            changed ();
        });

        notify["has-palettes"].connect (() => {
            changed ();
        });

        if (runner != null) {
            var delegate = runner.delegate as RunnerDelegate;

            delegate.bind_property ("has-palettes", this, "has-palettes", SYNC_CREATE);
        } else if (snapshot != null) {
            Hs.GameBoyModel model;

            try {
                var metadata = snapshot.get_metadata ();
                var model_str = metadata.get_string ("Game Boy", "Model");

                model = Model.from_string (model_str);
            } catch (Error e) {
                critical ("Failed to parse GB model from snapshot");
                model = GAME_BOY;
            }

            has_palettes = model == GAME_BOY || model == GAME_BOY_POCKET;
        } else {
            bool model_set = settings.get_user_value ("model") != null;
            Hs.GameBoyModel model;

            if (model_set) {
                var model_str = settings.get_string ("model");
                model = Model.from_string (model_str);
            } else {
                model = Model.get_auto_for_game (game);
            }

            has_palettes = model == GAME_BOY || model == GAME_BOY_POCKET;
        }

        settings.bind ("palette", this, "palette", GET);
    }

    public override string get_path () {
        return "/org/gnome/World/Highscore2/platforms/game-boy/game-boy.glsl";
    }

    public override void setup (GLShader shader, int screen_id) {
        shader.set_uniform_bool ("u_recolor", has_palettes);
        shader.set_uniform_vec3_array ("u_sourcePalette", source_palette);
        shader.set_uniform_vec3_array ("u_targetPalette", shader_colors);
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
}
