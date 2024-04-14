// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadMapAnalogPopover : GamepadMapPopover {
    public Gamepad.Analog analog { get; construct; }

    private unowned Gtk.Stack stack;

    public GamepadMapAnalogPopover (GamepadMappingEditor editor, GamepadType gamepad_type, Gamepad.Analog analog) {
        Object (editor: editor, gamepad_type: gamepad_type, analog: analog);
    }

    private void add_button_page (
        Gamepad.Button button,
        string icon_name,
        string tooltip,
        string label
    ) {
        var section = new GamepadMapButtonSection (
            editor, button, icon_name, label
        );

        var page = stack.add_child (section);
        page.title = name;
        page.icon_name = icon_name;

        section.save_and_close.connect (() => {
            editor.save_mapping ();
        });
    }

    private void add_axis_page (
        bool horiz,
        string icon_name,
        string tooltip,
        string label
    ) {
        var section = new GamepadMapAxisSection (
            editor, analog, horiz, icon_name, label
        );

        var page = stack.add_child (section);
        page.title = name;
        page.icon_name = icon_name;

        section.save_and_close.connect (() => {
            editor.save_mapping ();
        });
    }

    construct {
        var box = new Gtk.Box (VERTICAL, 6);

        var stack = new Gtk.Stack () {
            vhomogeneous = false,
        };

        this.stack = stack;

        add_axis_page (
            true, "gamepad-map-horizontal-symbolic",
            _("Horizontal"), _("Move the stick horizontally")
        );

        add_axis_page (
            false, "gamepad-map-vertical-symbolic",
            _("Vertical"), ("Move the stick vertically")
        );

        add_button_page (
            analog.get_button (), "gamepad-map-button-symbolic",
            _("Press"), _("Press the stick")
        );

        var switcher = new Gtk.StackSwitcher () {
            stack = stack,
        };

        box.append (switcher);
        box.append (stack);

        child = box;
    }

    protected override void gamepad_event_cb (Manette.Event event) {
        var child = stack.visible_child;

        if (child is GamepadMapAxisSection) {
            var section = child as GamepadMapAxisSection;

            section.gamepad_event_cb (event);
        }

        if (child is GamepadMapButtonSection) {
            var section = child as GamepadMapButtonSection;

            section.gamepad_event_cb (event);
        }
    }
}
