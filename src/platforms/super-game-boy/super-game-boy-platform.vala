// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SuperGameBoy.Platform : SuperNes.Platform {
    construct {
        platform = SUPER_GAME_BOY;
        id = "super-game-boy";
    }

    public override string get_name (Region region) {
        return _("Super Game Boy");
    }

    public override string[] get_mime_types () {
        return {};
    }

    public override string[] get_extensions () {
        return {};
    }

#if UI_PROCESS
    public override Highscore.Platform get_effective_platform (Game game) {
        return GameBoy.Model.get_effective_platform (game);
    }

    public override Highscore.Platform get_presentation_platform (Game game) {
        return GameBoy.Model.get_presentation_platform (game);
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

    public override SnapshotPlatformMetadata? create_snapshot_metadata () {
        return new GameBoy.SnapshotMetadata ();
    }
#endif
}
