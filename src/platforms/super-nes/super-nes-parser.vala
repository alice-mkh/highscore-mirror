// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SuperNes.Parser : GameParser {
    private string fingerprint;

    public Parser (Highscore.Platform platform, File file) {
        base (platform, file);
    }

    public override bool parse () throws Error {
        fingerprint = Fingerprint.get_uid (file, platform.id);

        var checksum = fingerprint.replace ("snes-", "");

        var sgb_platform = PlatformRegister.get_register ().get_platform ("super-game-boy");
        var list = FirmwareManager.get_instance ().list_firmware_for_platform (sgb_platform);

        // Super Game Boy ROMs are valid SNES ROMs, but we should skip them
        if (list.matches (checksum, null))
            return false;

        return true;
    }

    public override string get_media_uid () throws Error {
        return fingerprint;
    }
}
