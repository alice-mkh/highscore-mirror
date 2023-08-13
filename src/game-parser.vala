// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameParser : Object {
    public Platform platform { get; construct; }
    public File file { get; construct; }

    public GameParser (Platform platform, File file) {
        Object (platform: platform, file: file);
    }

    public virtual void parse () throws Error {
    }

    public virtual string get_uid () throws Error {
        return Fingerprint.get_uid (file, platform.prefix);
    }

    public virtual string get_title () throws Error {
        return Filename.get_title (file);
    }

    public virtual Game create_game () throws Error {
        var uid = get_uid ();
        var title = get_title ();

        return new Game (file, platform, uid, title);
    }

    public static GameParser create (Platform platform, File file) {
        var type = platform.parser_type;

        if (type == Type.NONE) {
            var base_platform = platform.platform.get_base_platform ();
            var base_platform_object = PlatformRegister.get_register ().get_platform (base_platform);

            type = base_platform_object.parser_type;
        }

        if (type == Type.NONE)
            type = typeof (GameParser);

        return Object.new (type, platform: platform, file: file) as GameParser;
    }
}
