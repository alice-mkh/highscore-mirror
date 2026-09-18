// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.VideoFilterMacro : Object {
    public string name { get; construct; }
    public string value { get; construct; }

    public VideoFilterMacro (string name, string value) {
        Object (name: name, value: value);
    }
}
