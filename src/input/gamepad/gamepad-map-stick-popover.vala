// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadMapStickPopover : GamepadMapPopover {
    public Gamepad.Stick stick { get; construct; }

    private unowned Adw.ViewStack stack;

    public GamepadMapStickPopover (GamepadMappingEditor editor, GamepadType gamepad_type, Gamepad.Stick stick) {
        Object (editor: editor, gamepad_type: gamepad_type, stick: stick);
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

        var page = stack.add (section);
        page.title = label;
        page.icon_name = icon_name;

        section.save_and_close.connect (save_and_close_cb);
    }

    private void add_axis_page (
        bool horiz,
        string icon_name,
        string tooltip,
        string label
    ) {
        var section = new GamepadMapStickSection (
            editor, stick, horiz, icon_name, label
        );

        var page = stack.add (section);
        page.title = label;
        page.icon_name = icon_name;

        section.save_and_close.connect (save_and_close_cb);
    }

    private void save_and_close_cb () {
        editor.save_mapping ();
    }

    construct {
        var box = new Gtk.Box (VERTICAL, 6);

        var stack = new Adw.ViewStack () {
            vhomogeneous = false,
            enable_transitions = true,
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
            stick.get_button (), "gamepad-map-button-symbolic",
            _("Press"), _("Press the stick")
        );

        var switcher = new Adw.InlineViewSwitcher () {
            stack = stack,
            display_mode = ICONS,
        };

        box.append (switcher);
        box.append (stack);

        child = box;

        control_id = gamepad_type.get_stick_id (stick);
    }

    protected override void button_pressed_cb (uint index) {
        var child = stack.visible_child;

        if (child is GamepadMapButtonSection) {
            var section = child as GamepadMapButtonSection;

            section.button_pressed_cb (index);
        }
    }

    protected override void button_released_cb (uint index) {
        var child = stack.visible_child;

        if (child is GamepadMapButtonSection) {
            var section = child as GamepadMapButtonSection;

            section.button_released_cb (index);
        }
    }

    protected override void absolute_axis_changed_cb (uint index, double value) {
        var child = stack.visible_child;

        if (child is GamepadMapStickSection) {
            var section = child as GamepadMapStickSection;

            section.absolute_axis_changed_cb (index, value);
        }

        if (child is GamepadMapButtonSection) {
            var section = child as GamepadMapButtonSection;

            section.absolute_axis_changed_cb (index, value);
        }
    }

    protected override void hat_axis_changed_cb (uint index, int8 value) {
        var child = stack.visible_child;

        if (child is GamepadMapButtonSection) {
            var section = child as GamepadMapButtonSection;

            section.hat_axis_changed_cb (index, value);
        }
    }
}
