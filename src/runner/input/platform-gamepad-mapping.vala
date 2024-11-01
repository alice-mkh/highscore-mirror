// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlatformGamepadMapping : Object {
    public struct Button {
        Gamepad.Button button;
        string control;
    }

    public struct Stick {
        Gamepad.Stick stick;
        string control;
    }

    public struct Layer {
        Gamepad.Button button;
        string name;
        PlatformGamepadMapping mapping;
    }

    private Button[] buttons;
    private Stick[] sticks;
    private Layer[] layers;

    construct {
        buttons = {};
        sticks = {};
        layers = {};
    }

    public void map_button (Gamepad.Button button, string control) {
        Button mapping = { button, control };

        buttons += mapping;
    }

    public void map_dpad (string dpad) {
        map_button (UP,    @"$dpad:up");
        map_button (DOWN,  @"$dpad:down");
        map_button (LEFT,  @"$dpad:left");
        map_button (RIGHT, @"$dpad:right");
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

    public void add_layer (Gamepad.Button button, string name, PlatformGamepadMapping mapping) {
        Layer layer = { button, name, mapping };

        layers += layer;
    }

    public Button[] list_button_mappings () {
        return buttons;
    }

    public Stick[] list_stick_mappings () {
        return sticks;
    }

    public Layer[] list_layers () {
        return layers;
    }
}
