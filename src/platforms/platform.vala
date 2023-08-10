// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Platform : Object {
    public Hs.Platform platform { get; construct; }
    public string name { get; construct; }
    public string prefix { get; construct; }

	public Type input_handler_type { get; set; default = Type.NONE; }

    private string[] mime_types;

    public Platform (Hs.Platform platform, string name, string mime_type, string prefix) {
        Object (platform: platform, name: name, prefix: prefix);

        mime_types = { mime_type };
    }

    public Platform.with_mime_types (Hs.Platform platform, string name, string[] mime_types, string prefix) {
        Object (platform: platform, name: name, prefix: prefix);

        this.mime_types = mime_types;
    }

    public string[] get_mime_types () {
        return mime_types;
    }

    public static uint hash (Platform platform) {
        return int_hash (platform.platform);
    }

    public static bool equal (Platform a, Platform b) {
        return a == b || a.platform == b.platform;
    }

    public static int compare (Platform a, Platform b) {
        return a.name.collate (b.name);
    }

    public InputHandler? create_input_handler () {
        if (input_handler_type == Type.NONE)
            return null;

        return Object.new (input_handler_type) as InputHandler;
    }
}
