// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.KeyboardBindings : Object {
    public struct KeyBinding {
        Keyboard.Key key;
        string control;
    }

    private KeyBinding[] keys;
    private HashTable<string, GenericSet<Keyboard.Key>?> control_to_keys;

    construct {
        keys = {};
        control_to_keys = new HashTable<string, GenericSet<Keyboard.Key>?> (str_hash, str_equal);
    }

    public void bind (Keyboard.Key key, string control) requires (key != NONE) {
        KeyBinding binding = { key, control };

        keys += binding;

        if (!(control in control_to_keys))
            control_to_keys[control] = new GenericSet<Keyboard.Key> (direct_hash, direct_equal);

        control_to_keys[control].add (key);
    }

    public KeyBinding[] list_key_bindings () {
        return keys;
    }

    public Keyboard.Key[] get_keys_for_control (string control, string? qualifier = null) {
        var qualified_control = control;

        if (qualifier != null)
            qualified_control = @"$control:$qualifier";

        Keyboard.Key[] ret = {};

        if (qualified_control in control_to_keys) {
            var values = control_to_keys[qualified_control].get_values ();

            values.sort ((a, b) => a - b);

            foreach (var key in values)
                ret += key;
        }

        return ret;
    }
}
