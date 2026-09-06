// This file is part of Highscore. License: GPL-3.0-or-later

[Flags]
internal enum Highscore.Nes.System {
    FAMICOM,
    NES_NTSC,
    NES_PAL,
    DENDY,
    ANY = FAMICOM | NES_NTSC | NES_PAL;

    public string to_string () {
        string[] strs = {};

        if (FAMICOM in this)
            strs += "famicom";
        if (NES_NTSC in this)
            strs += "nes-ntsc";
        if (NES_PAL in this)
            strs += "nes-pal";
        if (DENDY in this)
            strs += "dendy";

        return "%s".printf (string.joinv ("|", strs));
    }

    private static System? from_string_single (string str) {
        if (str == "famicom")
            return FAMICOM;

        if (str == "nes-ntsc")
            return NES_NTSC;

        if (str == "nes-pal")
            return NES_PAL;

        if (str == "dendy")
            return DENDY;

        return null;
    }

    public static System? from_string (string str) {
        var parts = str.split ("|");

        System ret = 0;

        foreach (var part in parts) {
            var pak = from_string_single (part.strip ());
            if (pak == null)
                return null;

            ret |= pak;
        }

        return ret;
    }
}
