// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/input/keyboard/keyboard-mapping-preview.ui")]
public class Highscore.KeyboardMappingPreview : Adw.Bin {
    public Game game { get; construct; }
    public string? controller_type { get; set; }

    private PlatformControls controls;
    private HashTable<string, Gtk.Box> section_widgets;

    [GtkChild]
    private unowned Gtk.FlowBox controls_box;

    public KeyboardMappingPreview (Game game) {
        Object (game: game);
    }

    construct {
        controls = PlatformControls.create (game.platform);
        controller_type = controls.default_controller;

        section_widgets = new HashTable<string, Gtk.Box> (str_hash, str_equal);

        notify["controller-type"].connect (update_ui);

        update_ui ();
    }

    static construct {
        set_css_name ("keyboard-mapping-preview");
    }

    private void update_ui () {
        var global_controller = controls.global_controller;
        PlatformController controller = null;
        if (controller_type != null)
            controller = controls.get_controller (controller_type);

        PlatformKeyboardMapping? mapping, global_mapping;

        if (global_controller != null)
            global_mapping = global_controller.default_keyboard_mapping;
        else
            global_mapping = null;

        if (controller != null)
            mapping = controller.default_keyboard_mapping;
        else
            mapping = null;

        foreach (var section_widget in section_widgets.get_values ())
            controls_box.remove (section_widget);

        section_widgets.remove_all ();

        if (mapping != null)
            add_controls (controller, mapping);

        if (global_mapping != null)
            add_controls (global_controller, global_mapping);

        if (section_widgets.size () >= 3)
            controls_box.halign = FILL;
        else
            controls_box.halign = CENTER;
    }

    private void add_controls (PlatformController controller, PlatformKeyboardMapping mapping) {
        var all_controls = controller.list_controls ();

        foreach (var control in all_controls)
            add_control (control, mapping);
    }

    private void add_control (Control control, PlatformKeyboardMapping? mapping) {
        if (!(control.section in section_widgets)) {
            var box = new Gtk.Box (VERTICAL, 12);
            box.add_css_class ("section");
            box.add_css_class (control.section);

            section_widgets[control.section] = box;

            controls_box.append (box);
        }

        switch (control.get_control_type ()) {
            case BUTTON:
                add_control_with_qualifier (control, null, mapping);
                break;
            case DPAD:
            case STICK:
                add_control_with_qualifier (control, "up",    mapping);
                add_control_with_qualifier (control, "left",  mapping);
                add_control_with_qualifier (control, "right", mapping);
                add_control_with_qualifier (control, "down",  mapping);
                break;
            case POINTER:
                break;
            case ROTARY:
                add_control_with_qualifier (control, "left",  mapping);
                add_control_with_qualifier (control, "right", mapping);
                break;
            default:
                assert_not_reached ();
        }
    }

    private void add_control_with_qualifier (Control control, string? qualifier, PlatformKeyboardMapping mapping) {
        var keycode = mapping.get_key_for_control (control.id, qualifier);
        var key_name = KeyboardUtils.get_key_name (keycode);
        string control_name;

        if (qualifier == null)
            control_name = control.name;
        else
            control_name = control.get_name_for_qualifier (qualifier);

        var box = new Gtk.Box (HORIZONTAL, 12);

        var shortcut_label = new Gtk.ShortcutLabel (key_name);
        var shortcut_mask = new MaskBin () {
            child = shortcut_label,
        };
        shortcut_mask.add_css_class ("shortcut-mask-bin");

        var mapping_label = new IconLabel (control_name);
        mapping_label.add_css_class ("numeric");

        box.append (shortcut_mask);
        box.append (mapping_label);

        var section_box = section_widgets[control.section];
        section_box.append (box);
    }
}
