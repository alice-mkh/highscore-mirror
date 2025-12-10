// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/display/overlay-menu/controls/controls-preview-keyboard.ui")]
public class Highscore.ControlsPreviewKeyboard : Adw.Bin {
    public Game? game { get; construct; }
    public Platform platform { get; construct; }
    public Runner? runner { get; construct; }
    public uint player { get; construct; }
    public string? controller_type { get; set; }

    public bool compact { get; set; }

    private PlatformControllerSet controller_set;
    private HashTable<string, Gtk.Box> sections;

    [GtkChild]
    private unowned Gtk.FlowBox controls_box;

    public ControlsPreviewKeyboard (Game? game, Platform platform, Runner? runner, uint player) {
        Object (game: game, platform: platform, runner: runner, player: player);
    }

    construct {
        controller_set = platform.create_controller_set ();

        controller_type = controller_set.default_controller;

        sections = new HashTable<string, Gtk.Box> (str_hash, str_equal);

        notify["controller-type"].connect (update_ui);
        notify["compact"].connect (update_flowbox);

        if (runner != null)
            runner.controls_enabled_changed.connect (update_ui);

        update_ui ();
    }

    ~ControlsPreviewKeyboard () {
        if (runner != null)
            runner.controls_enabled_changed.disconnect (update_ui);
    }

    static construct {
        set_css_name ("controls-preview-keyboard");
    }

    private void update_ui () {
        var global_controller = controller_set.global_controller;
        PlatformController controller = null;
        if (controller_type != null)
            controller = controller_set.get_controller (controller_type);

        PlatformKeyboardMapping? mapping, global_mapping;

        if (global_controller != null)
            global_mapping = global_controller.get_keyboard_mapping (game);
        else
            global_mapping = null;

        if (controller != null)
            mapping = controller.get_keyboard_mapping (game);
        else
            mapping = null;

        foreach (var section_widget in sections.get_values ())
            controls_box.remove (section_widget);

        sections.remove_all ();

        if (controller != null)
            add_controls (controller, mapping);
        if (global_controller != null)
            add_controls (global_controller, global_mapping);

        if (controller != null)
            add_pointer_controls (controller);
        if (global_controller != null)
            add_pointer_controls (global_controller);

        update_flowbox ();
    }

    private void update_flowbox () {
        if (compact) {
            controls_box.halign = CENTER;
            controls_box.max_children_per_line = 1;
        } else if (sections.size () < 3) {
            controls_box.halign = CENTER;
            controls_box.max_children_per_line = uint.max (1, sections.size ());
        } else {
            controls_box.halign = FILL;
            controls_box.max_children_per_line = 3;
        }
    }

    private void add_controls (PlatformController controller, PlatformKeyboardMapping? mapping) {
        foreach (var section in controller.list_sections ()) {
            if (runner != null) {
                bool has_controls = false;

                foreach (var control in section.list_controls ()) {
                    if (runner.get_control_enabled (player, control.id)) {
                        has_controls = true;
                        break;
                    }
                }

                if (!has_controls)
                    break;
            }

            var box = new Gtk.Box (VERTICAL, 12);
            box.add_css_class ("section");
            box.add_css_class (section.id);

            sections[section.id] = box;

            controls_box.append (box);

            if (mapping == null)
                continue;

            foreach (var control in section.list_controls ()) {
                if (control.get_control_type () != POINTER)
                    add_control (control, mapping);
            }
        }
    }

    private void add_pointer_controls (PlatformController controller) {
        var screens = controller.list_screens ();
        foreach (int screen_id in screens) {
            var control = controller.get_for_screen (screen_id);
            if (control == null)
                continue;

            add_control (control, null);
        }
    }

    private void add_control (Control control, PlatformKeyboardMapping? mapping) {
        if (runner != null && !runner.get_control_enabled (player, control.id))
            return;

        switch (control.get_control_type ()) {
            case BUTTON:
            case TRIGGER:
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
                add_pointer_control (control);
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
        var keys = mapping.get_keys_for_control (control.id, qualifier);
        if (keys.length == 0)
            return;

        string control_name;
        if (qualifier == null)
            control_name = control.name;
        else
            control_name = control.get_name_for_qualifier (qualifier);

        var box = new Gtk.Box (HORIZONTAL, 12);
        var keycaps_box = new Gtk.Box (HORIZONTAL, 6);

        for (int i = 0; i < keys.length; i++) {
            if (i > 0) {
                var label = new Gtk.Label ("/");
                label.add_css_class ("dimmed");
                keycaps_box.append (label);
            }

            var keycap = new KeycapDisplay (keys[i]) {
                mask = true,
            };

            keycaps_box.append (keycap);
        }

        box.append (keycaps_box);

        var mapping_label = new IconLabel (control_name);
        mapping_label.add_css_class ("numeric");
        box.append (mapping_label);

        var section_box = sections[control.section.id];
        assert (section_box != null);

        section_box.append (box);
    }

    private void add_pointer_control (Control control) {
        if (runner != null && !runner.get_control_enabled (player, control.id))
            return;

        var box = new Gtk.Box (HORIZONTAL, 12);
        var icon = new Gtk.Image.from_icon_name ("pointer-input-symbolic");
        icon.add_css_class ("pointer-icon");

        var mapping_label = new IconLabel (control.name);
        mapping_label.add_css_class ("numeric");

        box.append (icon);
        box.append (mapping_label);

        var section_box = sections[control.section.id];
        assert (section_box != null);

        section_box.append (box);
    }
}
