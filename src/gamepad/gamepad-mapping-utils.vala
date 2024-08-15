// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.GamepadMappingUtils {
    public delegate void ParseMappingFunc (string id, string value);

    public void parse_mapping (Gamepad gamepad, ParseMappingFunc func) {
        var mapping = gamepad.device.get_mapping ();
        var parts = mapping.split (",");

        foreach (var part in parts) {
            if (!part.contains (":"))
                continue;

            var inner_parts = part.split (":");

            if (inner_parts.length != 2) {
                warning ("Invalid mapping: %s", part);
                continue;
            }

            if (inner_parts[0] == "platform")
                continue;

            var id = inner_parts[0];
            var value = inner_parts[1];

            func (id, value);
        }
    }
}
