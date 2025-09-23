// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SuperGameBoy.Platform : SuperNes.Platform {
    public Platform (SuperNes.Platform parent) {
        Object (parent: parent);
    }

    construct {
        platform = SUPER_GAME_BOY;
        id = "super-game-boy";
        name = _("Super Game Boy");
        icon_name = "platform-super-game-boy-symbolic";

        set_mime_types ({});
        set_extensions ({});

        // Inherit these from Game Boy
        snapshot_metadata_type = typeof (GameBoy.SnapshotMetadata);
    }

    public override Highscore.Platform get_effective_platform (Game game) {
        return GameBoy.Model.get_effective_platform (game);
    }

    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
    }

    public override GameMetadata? create_metadata () {
        return new GameBoy.Metadata.empty ();
    }

    public override GameParser create_parser (File file) {
        return new GameBoy.Parser (this, file);
    }

    public override PlatformProperties? create_properties (Game game) {
        return new GameBoy.Properties (game);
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
        return new GameBoy.ScreenSet (mode, game, runner, snapshot);
    }
}
