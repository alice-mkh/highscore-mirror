// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PcEngine.Parser : GameParser {
    private string fingerprint;

    public Parser (Highscore.Platform platform, File file) {
        base (platform, file);
    }

    public override bool parse () throws Error {
        var info = file.query_info (FileAttribute.STANDARD_SIZE, NONE);
        int64 size = info.get_size ();

        bool has_header = (size & 0x200) == 0x200;

        fingerprint = Fingerprint.get_uid_for_chunk (
            file, platform.id, has_header ? 0x200 : 0
        );

        var checksum = fingerprint.replace ("pc-engine-", "");

        var cd_platform = PlatformRegistry.get_instance ().get_platform (PC_ENGINE_CD);
        var list = FirmwareManager.get_instance ().list_firmware_for_platform (cd_platform);

        // System cards are valid PC Engine ROMs, but we should skip them
        if (unlikely (list.matches_md5 (checksum))) {
            parser_debug ("PC Engine CD BIOS, skipping");
            return false;
        }

        return true;
    }

    public override string get_media_uid () throws Error {
        return fingerprint;
    }
}
