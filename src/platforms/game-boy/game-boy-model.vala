// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.GameBoy.Model {
    internal Hs.GameBoyModel from_string (string str) {
        if (str == "dmg" || str == "game-boy" || str == "Game Boy")
            return DMG;
        if (str == "mgb" || str == "mbg" || str == "game-boy-pocket" || str == "Game Boy Pocket")
            return MGB;
        if (str == "cgb" || str == "game-boy-color" || str == "Game Boy Color")
            return CGB;
        if (str == "agb" || str == "game-boy-advance" || str == "Game Boy Advance")
            return AGB;
        if (str == "sgb" || str == "super-game-boy" || str == "Super Game Boy")
            return SGB;
        if (str == "sgb2" || str == "super-game-boy-2" || str == "Super Game Boy 2")
            return SGB2;

        critical ("Unknown Game Boy model: %s", str);
        return DMG;
    }

    internal string to_string (Hs.GameBoyModel model) {
        switch (model) {
            case DMG:
                return "dmg";
            case MGB:
                return "mgb";
            case CGB:
                return "cgb";
            case AGB:
                return "agb";
            case SGB:
                return "sgb";
            case SGB2:
                return "sgb2";
            default:
                assert_not_reached ();
        }
    }

    internal string to_display_name (Hs.GameBoyModel model) {
        switch (model) {
            case DMG:
                return _("Game Boy");
            case MGB:
                return _("Game Boy Pocket");
            case CGB:
                return _("Game Boy Color");
            case AGB:
                return _("Game Boy Advance");
            case SGB:
                return _("Super Game Boy");
            case SGB2:
                return _("Super Game Boy 2");
            default:
                assert_not_reached ();
        }
    }

    private Hs.GameBoyModel get_for_game (Game game) {
        var settings = game.get_settings ().get_platform (GAME_BOY);

        if (settings.get_user_value ("model") != null) {
            var model_str = settings.get_string ("model");
            return GameBoy.Model.from_string (model_str);
        }

        var metadata = game.metadata as GameBoy.Metadata;
        return metadata.get_default_model ();
    }

    internal Highscore.Platform get_effective_platform (Game game) {
        var model = get_for_game (game);

        switch (model) {
            case DMG:
            case MGB:
                return PlatformRegistry.get_instance ().get_platform (GAME_BOY);
            case CGB:
            case AGB:
                return PlatformRegistry.get_instance ().get_platform (GAME_BOY_COLOR);
            case SGB:
            case SGB2:
                return PlatformRegistry.get_instance ().get_platform (SUPER_GAME_BOY);
            default:
                assert_not_reached ();
        }
    }

    internal Highscore.Platform get_presentation_platform (Game game) {
        var model = get_for_game (game);

        switch (model) {
            case DMG:
            case MGB:
                return PlatformRegistry.get_instance ().get_platform (GAME_BOY);
            case CGB:
                return PlatformRegistry.get_instance ().get_platform (GAME_BOY_COLOR);
            case AGB:
                return PlatformRegistry.get_instance ().get_platform (GAME_BOY_ADVANCE);
            case SGB:
            case SGB2:
                return PlatformRegistry.get_instance ().get_platform (SUPER_GAME_BOY);
            default:
                assert_not_reached ();
        }
    }
}
