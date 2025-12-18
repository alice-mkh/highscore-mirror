// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.NintendoDs.Metadata : Object, GameMetadata {
    private const float SCREEN_HEIGHT = 192;
    private const int DEFAULT_SCREEN_GAP = 80;

    public string game_code { get; set; }

    private int screen_gap = -1;

    public Metadata (string game_code) {
        Object (game_code: game_code);
    }

    public Metadata.empty () {}

    public float get_screen_gap () {
        if (screen_gap < 0) {
            var db = JsonUtils.read_database ("nintendo-ds-screen-gap").get_object ();
            var code_prefix = game_code.substring (0, 3);

            screen_gap = (int) db.get_int_member_with_default (code_prefix, DEFAULT_SCREEN_GAP);
        }

        return screen_gap / SCREEN_HEIGHT;
    }

    protected VariantType serialize_type () {
        return VariantType.BYTESTRING;
    }

    protected Variant serialize () {
        return new Variant.bytestring (game_code);
    }

    protected void deserialize (Variant variant) {
        game_code = variant.get_bytestring ();
    }
}
