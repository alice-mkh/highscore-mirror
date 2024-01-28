// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoy.RunnerDelegate : Highscore.RunnerDelegate {
    private Hs.GameBoyModel model;

    public bool has_palettes { get; private set; }
    public string? palette { get; set; }

    construct {
        notify["palette"].connect (() => {
            var proxy = runner.platform_proxy as Proxy;
            var metadata = runner.game.metadata as Metadata;

            var colors = parse_palette_with_overrides (metadata, palette);

            proxy.set_palette.begin (colors);
        });

        var settings = new GameSettings (runner.game).get_platform ();

        if (settings.get_user_value ("model") == null) {
            var model = Model.get_auto_for_game (runner.game);
            settings.set_string ("model", Model.to_string (model));
        }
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

    public override async void before_reset () throws Error {
        var proxy = runner.platform_proxy as Proxy;
        var metadata = runner.game.metadata as Metadata;

        var settings = new GameSettings (runner.game).get_platform ();
        bool model_set = settings.get_user_value ("model") != null;

        if (model_set) {
            var model_str = settings.get_string ("model");
            model = Model.from_string (model_str);
        } else {
            model = Model.get_auto_for_game (runner.game);
        }

        switch (model) {
            case GAME_BOY:
            case GAME_BOY_POCKET:
                var gbc_palette = metadata.get_special_gbc_palette ();
                var sgb_palette = metadata.get_special_sgb_palette ();

                if (gbc_palette != null)
                    palette = "gbc-special";
                else if (sgb_palette != null)
                    palette = "sgb-special";
                else
                    palette = "grayscale";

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

        yield proxy.set_model (model);
    }

    public override async void save_state (KeyFile metadata) throws Error {
        metadata.set_string ("Game Boy", "Model", Model.to_string (model));

        if (model == GAME_BOY || model == GAME_BOY_POCKET)
            metadata.set_string ("Game Boy", "Palette", palette);
    }

    public override async void load_state (KeyFile metadata) throws Error {
        var game_metadata = runner.game.metadata as Metadata;
        var proxy = runner.platform_proxy as Proxy;
        var model_str = metadata.get_string ("Game Boy", "Model");

        model = Model.from_string (model_str);
        yield proxy.set_model (model);

        if (model == SUPER_GAME_BOY || model == SUPER_GAME_BOY_2) {
            var sgb_palette = game_metadata.get_special_sgb_palette ();
            if (sgb_palette == null)
                sgb_palette = Palette.DEFAULT_SGB_PALETTE;

            yield proxy.set_palette (sgb_palette.get_colors ());
        }

        if (model == GAME_BOY_COLOR || model == GAME_BOY_ADVANCE)
            yield proxy.set_palette (Palette.DEFAULT_GBC_PALETTE.get_colors ());

        if (model == GAME_BOY || model == GAME_BOY_POCKET) {
            palette = "grayscale";

            if (metadata.has_key ("Game Boy", "Palette"))
                palette = metadata.get_string ("Game Boy", "Palette");

            has_palettes = true;
        } else {
            has_palettes = false;
        }
    }

    public override Gtk.Widget? create_header_widget () {
        var metadata = runner.game.metadata as Metadata;
        var switcher = new PaletteSwitcher (metadata);

        bind_property ("has-palettes", switcher, "visible", SYNC_CREATE);
        bind_property ("palette", switcher, "palette", SYNC_CREATE | BIDIRECTIONAL);

        return switcher;
    }
}
