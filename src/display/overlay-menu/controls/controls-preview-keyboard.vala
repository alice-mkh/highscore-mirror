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
    private HashTable<string, Gtk.SizeGroup> size_groups;

    [GtkChild]
    private unowned Gtk.FlowBox controls_box;

    public ControlsPreviewKeyboard (Game? game, Platform platform, Runner? runner, uint player) {
        Object (game: game, platform: platform, runner: runner, player: player);
    }

    construct {
        controller_set = platform.create_controller_set (game);

        controller_type = controller_set.default_controller;

        sections = new HashTable<string, Gtk.Box> (str_hash, str_equal);
        size_groups = new HashTable<string, Gtk.SizeGroup> (str_hash, str_equal);

        notify["controller-type"].connect (update_ui);
        notify["compact"].connect (update_flowbox);

        if (runner != null)
            runner.controls_enabled_changed.connect (update_ui);

        var watcher = ControlsWatcher.get_instance ();
        watcher.controls_changed.connect (controls_changed_cb);

        if (game != null)
            watcher.game_controls_changed.connect (game_controls_changed_cb);

        update_ui ();
    }

    ~ControlsPreviewKeyboard () {
        if (runner != null)
            runner.controls_enabled_changed.disconnect (update_ui);

        var watcher = ControlsWatcher.get_instance ();
        watcher.controls_changed.disconnect (controls_changed_cb);

        if (game != null)
            watcher.game_controls_changed.disconnect (game_controls_changed_cb);
    }

    static construct {
        set_css_name ("controls-preview-keyboard");
    }

    private void controls_changed_cb (string id) {
        if (id == controller_type)
            update_ui ();
    }

    private void game_controls_changed_cb (Game game, string id) {
        if (game == this.game)
            controls_changed_cb (id);
    }

    private void update_ui () {
        var global_controller = controller_set.global_controller;
        PlatformController controller = null;
        if (controller_type != null)
            controller = controller_set.get_controller (controller_type);

        KeyboardBindings? bindings, global_bindings;

        if (global_controller != null)
            global_bindings = global_controller.get_keyboard_bindings ();
        else
            global_bindings = null;

        if (controller != null)
            bindings = controller.get_keyboard_bindings ();
        else
            bindings = null;

        foreach (var section_widget in sections.get_values ())
            controls_box.remove (section_widget);

        sections.remove_all ();
        size_groups.remove_all ();

        if (controller != null)
            add_controls (controller, bindings);
        if (global_controller != null)
            add_controls (global_controller, global_bindings);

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

    private void add_controls (PlatformController controller, KeyboardBindings? bindings) {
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

            var title_label = new Gtk.Label (section.title) {
                xalign = 0,
            };

            title_label.add_css_class ("title");

            box.append (title_label);

            sections[section.id] = box;
            size_groups[section.id] = new Gtk.SizeGroup (HORIZONTAL);

            controls_box.append (box);

            if (bindings == null)
                continue;

            foreach (var control in section.list_controls ()) {
                if (control.get_control_type () != POINTER)
                    add_control (control, bindings);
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

    private void add_control (Control control, KeyboardBindings? bindings) {
        if (runner != null && !runner.get_control_enabled (player, control.id))
            return;

        switch (control.get_control_type ()) {
            case BUTTON:
            case TRIGGER:
                add_control_with_qualifier (control, null, bindings);
                break;
            case DPAD:
            case STICK:
                add_control_with_qualifier (control, "up",    bindings);
                add_control_with_qualifier (control, "left",  bindings);
                add_control_with_qualifier (control, "down",  bindings);
                add_control_with_qualifier (control, "right", bindings);
                break;
            case POINTER:
                add_pointer_control (control);
                break;
            case ROTARY:
                add_control_with_qualifier (control, "left",  bindings);
                add_control_with_qualifier (control, "right", bindings);
                break;
            default:
                assert_not_reached ();
        }
    }

    private void add_control_with_qualifier (
        Control control,
        string? qualifier,
        KeyboardBindings bindings
    ) {
        var keys = bindings.get_keys_for_control (control.id, qualifier);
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

        var binding_label = new IconLabel (control_name);
        binding_label.add_css_class ("numeric");
        box.append (binding_label);

        var section_box = sections[control.section.id];
        assert (section_box != null);

        section_box.append (box);

        var group = size_groups[control.section.id];
        assert (group != null);
        group.add_widget (keycaps_box);
    }

    private void add_pointer_control (Control control) {
        if (runner != null && !runner.get_control_enabled (player, control.id))
            return;

        var box = new Gtk.Box (HORIZONTAL, 12);
        var icon = new Gtk.Image.from_icon_name ("pointer-input-symbolic");
        icon.add_css_class ("pointer-icon");

        var binding_label = new IconLabel (control.name);
        binding_label.add_css_class ("numeric");

        box.append (icon);
        box.append (binding_label);

        var section_box = sections[control.section.id];
        assert (section_box != null);

        section_box.append (box);

        var group = size_groups[control.section.id];
        assert (group != null);
        group.add_widget (icon);
    }
}
