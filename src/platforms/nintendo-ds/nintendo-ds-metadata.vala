// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.NintendoDs.Metadata : Object, GameMetadata {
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
            var db = new GameDatabase ("nintendo-ds-screen-gap");
            var code_prefix = game_code.substring (0, 3);

            if (db.has_record (code_prefix))
                screen_gap = db.get_int (code_prefix);
            else
                screen_gap = DEFAULT_SCREEN_GAP;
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
