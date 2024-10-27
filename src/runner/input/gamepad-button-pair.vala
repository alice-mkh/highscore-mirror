// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadButtonPair {
    public Gamepad.Button button;
    public int layer;

    public GamepadButtonPair (Gamepad.Button button, int layer) {
        this.button = button;
        this.layer = layer;
    }

    public string to_string () {
        return button.get_id ();
    }

    public static uint hash (GamepadButtonPair pair) {
        return pair.button + (Gamepad.N_BUTTONS + 1) * (pair.layer);
    }

    public static bool equal (GamepadButtonPair a, GamepadButtonPair b) {
        return a.button == b.button && a.layer == b.layer;
    }
}
