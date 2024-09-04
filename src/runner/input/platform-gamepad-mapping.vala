// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlatformGamepadMapping : Object {
    public struct Button {
        GamepadButtonPair pair;
        string control;
    }

    public struct Stick {
        Gamepad.Stick stick;
        string control;
    }

    private Button[] buttons;
    private Stick[] sticks;

    construct {
        buttons = {};
        sticks = {};
    }

    public void map_button (Gamepad.Button button, string control) {
        Button mapping = { new GamepadButtonPair (button, null), control };

        buttons += mapping;
    }

    public void map_button_with_modifier (
        Gamepad.Button modifier,
        Gamepad.Button button,
        string control
    ) {
        Button mapping = { new GamepadButtonPair (button, modifier), control };

        buttons += mapping;
    }

    public void map_stick (Gamepad.Stick stick, string control) {
        Stick mapping = { stick, control };

        sticks += mapping;
    }

    public void map_stick_to_buttons (
        Gamepad.Stick stick,
        string? up,
        string? down,
        string? left,
        string? right
    ) {
        string dest = "%s|%s|%s|%s".printf (
            up ?? "",
            down ?? "",
            left ?? "",
            right ?? ""
        );

        Stick mapping = { stick, dest };

        sticks += mapping;
    }

    public Button[] list_button_mappings () {
        return buttons;
    }

    public Stick[] list_stick_mappings () {
        return sticks;
    }
}
