// This file is part of Highscore. License: GPL-3.0-or-later

// Documentation: https://7800.8bitdev.org/index.php/A78_Header_Specification
internal class Highscore.Atari7800.Parser : GameParser {
    private const string MAGIC_NUMBER = "ATARI7800";
    private const size_t CONTROLLER_OFFSET = 0x37;
    private const size_t HEADER_SIZE = 0x00;

    private string fingerprint;
    private Hs.Atari7800Controller controllers[2];

    public Parser (Platform platform, File file) {
        base (platform, file);
    }

    public override bool parse () throws Error {
        var stream = new DataInputStream (file.read ());

        bool has_header = true;

        // We only care about the controllers, so no need to check version
        stream.read_byte ();

        // Check magic number
        var magic_buffer = new uint8[MAGIC_NUMBER.length];
        stream.read (magic_buffer);

        for (int i = 0; i < MAGIC_NUMBER.length; i++) {
            if (magic_buffer[i] != ((uint8[]) MAGIC_NUMBER)[i]) {
                parser_debug ("No header found");
                has_header = false;
            }
        }

        fingerprint = Fingerprint.get_uid (file, platform.id);

        if (has_header) {
            uint8 controller_types[2];

            stream.seek (CONTROLLER_OFFSET, SET);

            stream.read (controller_types);

            for (int i = 0; i < 2; i++) {
                switch (controller_types[i]) {
                    case 0:
                        controllers[i] = NONE;
                        break;
                    case 1:
                        controllers[i] = JOYSTICK;
                        break;
                    case 2:
                        controllers[i] = LIGHTGUN;
                        break;
                    default:
                        controllers[i] = JOYSTICK;
                        break;
                }
            }

            parser_debug (
                "Found controllers [%s, %s] in the header",
                Controller.to_string (controllers[0]),
                Controller.to_string (controllers[1])
            );
        } else {
            var md5 = fingerprint.replace ("atari-7800-", "");

            var overrides = Overrides.find_controllers (md5);

            for (int i = 0; i < 2; i++)
                controllers[i] = overrides[i] ?? Hs.Atari7800Controller.JOYSTICK;

            parser_debug (
                "Found controllers [%s, %s] in the database",
                Controller.to_string (controllers[0]),
                Controller.to_string (controllers[1])
            );
        }

        return true;
    }

    public override string get_media_uid () throws Error {
        return fingerprint;
    }

    public override GameMetadata? get_metadata () throws Error {
        return new Metadata (controllers[0], controllers[1]);
    }
}
