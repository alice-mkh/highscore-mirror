// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoy.Platform : Highscore.Platform {
    construct {
        platform = GAME_BOY;
        id = "game-boy";
        name = _("Game Boy");
        icon_name = "platform-game-boy-symbolic";
        filter_platform = VideoFilterPlatform.GAME_BOY;

        add_color_correction_preference (new ColorCorrectionPreference (
            GAME_BOY,
            "color-correction-mode",
            _("Game Boy"),
            typeof (ColorCorrectionMode),
            value => ((ColorCorrectionMode) value).get_display_name (),
            ColorCorrectionMode.bind_settings
        ));
    }

    public override string[] get_mime_types () {
        return { "application/x-gameboy-rom" };
    }

    public override string[] get_extensions () {
        return { "gb", "sgb" };
    }

    public override PlatformControllerSet create_controller_set () {
        return new ControllerSet ();
    }

    public override GameMetadata? create_metadata () {
        return new Metadata.empty ();
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }

    public override PlatformProperties? create_properties (Game game) {
        return new Properties (game);
    }

    public override Highscore.Platform get_effective_platform (Game game) {
        return Model.get_effective_platform (game);
    }

    public override VideoFilterCategory get_effective_filter_categories (Game game) {
        var metadata = game.metadata as Metadata;

        return metadata.get_effective_filter_categories ();
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }

    public override Highscore.ScreenSet? create_screen_set (
        Highscore.ScreenSet.Mode mode,
        Game game,
        Runner? runner,
        Snapshot? snapshot
    ) requires (runner != null || snapshot != null) {
        return new ScreenSet (mode, game, runner, snapshot);
    }

    public override SnapshotPlatformMetadata? create_snapshot_metadata () {
        return new SnapshotMetadata ();
    }
}
