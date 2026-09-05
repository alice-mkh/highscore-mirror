// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.KeyboardBindings : Object {
    private struct KeyBinding {
        string control;
    }

    private HashTable<Keyboard.Key, KeyBinding?> bindings;
    private HashTable<string, GenericSet<Keyboard.Key>?> control_to_keys;

    construct {
        bindings = new HashTable<Keyboard.Key, KeyBinding?> (direct_hash, direct_equal);
        control_to_keys = new HashTable<string, GenericSet<Keyboard.Key>?> (str_hash, str_equal);
    }

    public void unbind (Keyboard.Key key) {
        var control = get_binding (key);
        if (control == null)
            return;

        bindings.remove (key);
        control_to_keys[control].remove (key);

        if (control_to_keys[control].length == 0)
            control_to_keys.remove (control);
    }

    public void bind (
        Keyboard.Key key,
        string control
    ) requires (key != NONE) requires (!has_binding (key)) {
        KeyBinding binding = { control };

        if (!(control in control_to_keys))
            control_to_keys[control] = new GenericSet<Keyboard.Key> (direct_hash, direct_equal);

        bindings[key] = binding;
        control_to_keys[control].add (key);
    }

    public Keyboard.Key[] list_keys () {
        Keyboard.Key[] ret = {};

        foreach (var key in bindings.get_keys ())
            ret += key;

        qsort_with_data<Keyboard.Key> (ret, sizeof (Keyboard.Key), Keyboard.Key.compare);

        return ret;
    }

    public bool has_binding (Keyboard.Key key) {
        return key in bindings;
    }

    public string? get_binding (Keyboard.Key key) {
        if (!has_binding (key))
            return null;

        return bindings[key].control;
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
