// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.ControlsPreviewGamepadSectionType {
    TOP_LEFT,
    TOP_RIGHT,
    FACE_TOP_LEFT,
    FACE_TOP_RIGHT,
    FACE_BOTTOM_LEFT,
    FACE_BOTTOM_RIGHT,
    SYSTEM_TOP_LEFT,
    SYSTEM_TOP_RIGHT,
    SYSTEM_BOTTOM_LEFT,
    SYSTEM_BOTTOM_RIGHT,
    BACK_LEFT,
    BACK_RIGHT,
    POINTER,
}

public class Highscore.ControlsPreviewGamepadSection : Gtk.Box {
    public Runner? runner { get; set; }
    public uint player { get; set; }
    public Game? game { get; set; }
    public Gamepad gamepad { get; set; }
    public GamepadType gamepad_type { get; set; }
    public PlatformControllerSet controller_set { get; set; }
    public string controller_type { get; set; }

    public ControlsPreviewGamepadSectionType section_type { get; set; }
    public Gtk.PackType align { get; set; default = START; }
    public bool autohide { get; set; default = true; }

    private Gtk.Label heading;

    private Gtk.Box[] control_widgets;

    private PlatformController? controller;
    private PlatformController? global_controller;

    private GamepadBindings? bindings;
    private GamepadBindings? global_bindings;

    private class LayerData {
        public GamepadBindings bindings;
        public bool active;

        public LayerData (GamepadBindings bindings) {
            this.bindings = bindings;
        }
    }

    private LayerData[] layers;

    construct {
        orientation = VERTICAL;
        spacing = 6;

        visible = false;

        control_widgets = {};

        heading = new Gtk.Label (null) {
            xalign = 0,
            ellipsize = END,
            visible = false,
        };
        heading.add_css_class ("title-4");
        append (heading);

        notify["gamepad"].connect (rebuild_ui);
        notify["gamepad-type"].connect (rebuild_ui);
        notify["controller-set"].connect (rebuild_ui);
        notify["controller-type"].connect (rebuild_ui);

        notify["section-type"].connect (rebuild_ui);
        notify["align"].connect (rebuild_ui);
        notify["autohide"].connect (rebuild_ui);
    }

    private string[] get_system_controls (GamepadType.SystemPosition pos) {
        GamepadType.SystemPosition? secondary_pos = null;

        string[] ret = {};

        if (gamepad_type.layout == NINTENDO_64 || gamepad_type.layout == SEGA) {
            if (pos == TOP_LEFT)
                secondary_pos = TOP_CENTER;
            else if (pos == BOTTOM_LEFT)
                secondary_pos = BOTTOM_CENTER;
        } else {
            if (pos == TOP_RIGHT)
                secondary_pos = TOP_CENTER;
            else if (pos == BOTTOM_RIGHT)
                secondary_pos = BOTTOM_CENTER;
        }

        if (gamepad_type.select_position == pos || gamepad_type.select_position == secondary_pos)
            ret += Gamepad.Button.SELECT.get_id ();
        if (gamepad_type.start_position == pos || gamepad_type.start_position == secondary_pos)
            ret += Gamepad.Button.START.get_id ();
        if (gamepad_type.home_position == pos || gamepad_type.home_position == secondary_pos)
            ret += Gamepad.Button.HOME.get_id ();
        if (gamepad_type.misc1_position == pos || gamepad_type.misc1_position == secondary_pos)
            ret += Gamepad.Button.MISC1.get_id ();
        if (gamepad_type.misc2_position == pos || gamepad_type.misc2_position == secondary_pos)
            ret += Gamepad.Button.MISC2.get_id ();

        return ret;
    }

    private string[] get_face_buttons_controls () {
        switch (gamepad_type.layout) {
            case STANDARD:
                return {
                    Gamepad.Button.NORTH.get_id (),
                    Gamepad.Button.WEST.get_id (),
                    Gamepad.Button.EAST.get_id (),
                    Gamepad.Button.SOUTH.get_id ()
                };
            case NINTENDO_64:
                return {
                    GamepadLayoutNintendo64.Button.B.get_button ().get_id (),
                    GamepadLayoutNintendo64.Button.A.get_button ().get_id (),
                };
            case SEGA:
                return {
                    GamepadLayoutSega.Button.A.get_button ().get_id (),
                    GamepadLayoutSega.Button.B.get_button ().get_id (),
                    GamepadLayoutSega.Button.C.get_button ().get_id (),
                    GamepadLayoutSega.Button.X.get_button ().get_id (),
                    GamepadLayoutSega.Button.Y.get_button ().get_id (),
                    GamepadLayoutSega.Button.Z.get_button ().get_id (),
                };
            default:
                assert_not_reached ();
        }
    }

    private inline string[] get_c_buttons_controls () {
        return {
            GamepadLayoutNintendo64.Button.C_UP.get_button ().get_id (),
            GamepadLayoutNintendo64.Button.C_LEFT.get_button ().get_id (),
            GamepadLayoutNintendo64.Button.C_RIGHT.get_button ().get_id (),
            GamepadLayoutNintendo64.Button.C_DOWN.get_button ().get_id ()
        };
    }

    private string[] get_stick_controls (Gamepad.Stick stick) {
        if (!gamepad_type.has_stick (stick))
            return {};

        var id = stick.get_id ();

        return {
            id,
            @"$id:up",
            @"$id:left",
            @"$id:right",
            @"$id:down",
            stick.get_button ().get_id ()
        };
    }

    private string[] get_possible_controls () {
        switch (section_type) {
            case TOP_LEFT:
                return { Gamepad.Trigger.LEFT.get_id (), Gamepad.Button.L.get_id () };
            case TOP_RIGHT:
                return { Gamepad.Trigger.RIGHT.get_id (), Gamepad.Button.R.get_id () };
            case SYSTEM_TOP_LEFT:
                return get_system_controls (TOP_LEFT);
            case SYSTEM_TOP_RIGHT:
                return get_system_controls (TOP_RIGHT);
            case SYSTEM_BOTTOM_LEFT:
                return get_system_controls (BOTTOM_LEFT);
            case SYSTEM_BOTTOM_RIGHT:
                return get_system_controls (BOTTOM_RIGHT);
            case BACK_LEFT:
                return { Gamepad.Button.L4.get_id (), Gamepad.Button.L5.get_id () };
            case BACK_RIGHT:
                return { Gamepad.Button.R4.get_id (), Gamepad.Button.R5.get_id () };
            case FACE_TOP_LEFT:
                if (gamepad_type.left_stick_above_dpad) {
                    return get_stick_controls (LEFT);
                } else {
                    return {
                        "dpad",
                        Gamepad.Button.UP.get_id (), Gamepad.Button.DOWN.get_id (),
                        Gamepad.Button.LEFT.get_id (), Gamepad.Button.RIGHT.get_id ()
                    };
                }
            case FACE_BOTTOM_LEFT:
                if (gamepad_type.left_stick_above_dpad) {
                    return {
                        "dpad",
                        Gamepad.Button.UP.get_id (), Gamepad.Button.DOWN.get_id (),
                        Gamepad.Button.LEFT.get_id (), Gamepad.Button.RIGHT.get_id ()
                    };
                } else {
                    return get_stick_controls (LEFT);
                }
            case FACE_TOP_RIGHT:
                if (!gamepad_type.right_stick_above_buttons)
                    return get_face_buttons_controls ();
                else if (gamepad_type.layout == NINTENDO_64)
                    return get_c_buttons_controls ();
                else
                    return get_stick_controls (RIGHT);
            case FACE_BOTTOM_RIGHT:
                if (gamepad_type.right_stick_above_buttons)
                    return get_face_buttons_controls ();
                else if (gamepad_type.layout == NINTENDO_64)
                    return get_c_buttons_controls ();
                else
                    return get_stick_controls (RIGHT);
            case POINTER:
                return {};
            default:
                assert_not_reached ();
        }
    }

    public void rebuild_ui () {
        if (gamepad == null || controller_set == null)
            return;

        foreach (var control in control_widgets)
            remove (control);

        control_widgets = {};

        global_controller = controller_set.global_controller;
        if (controller_type != null)
            controller = controller_set.get_controller (controller_type);

        if (global_controller != null)
            global_bindings = global_controller.get_gamepad_bindings (gamepad);
        else
            global_bindings = null;

        if (controller != null)
            bindings = controller.get_gamepad_bindings (gamepad);
        else
            bindings = null;

        heading.label = "";
        heading.visible = false;

        switch (section_type) {
            case TOP_LEFT:
                try_add_trigger (LEFT);
                if (gamepad_type.layout != SEGA)
                    try_add_button (L);
                break;
            case TOP_RIGHT:
                try_add_trigger (RIGHT);
                if (gamepad_type.layout != SEGA)
                    try_add_button (R);
                break;
            case SYSTEM_TOP_LEFT:
                try_add_system (TOP_LEFT);
                if (gamepad_type.layout == NINTENDO_64 || gamepad_type.layout == SEGA)
                    try_add_system (TOP_CENTER);
                break;
            case SYSTEM_TOP_RIGHT:
                try_add_system (TOP_RIGHT);
                if (gamepad_type.layout != NINTENDO_64 && gamepad_type.layout != SEGA)
                    try_add_system (TOP_CENTER);
                break;
            case SYSTEM_BOTTOM_LEFT:
                try_add_system (BOTTOM_LEFT);
                if (gamepad_type.layout == NINTENDO_64 || gamepad_type.layout == SEGA)
                    try_add_system (BOTTOM_CENTER);
                break;
            case SYSTEM_BOTTOM_RIGHT:
                try_add_system (BOTTOM_RIGHT);
                if (gamepad_type.layout != NINTENDO_64 && gamepad_type.layout != SEGA)
                    try_add_system (BOTTOM_CENTER);
                break;
            case BACK_LEFT:
                try_add_button (L4);
                try_add_button (L5);
                break;
            case BACK_RIGHT:
                try_add_button (R4);
                try_add_button (R5);
                break;
            case FACE_TOP_LEFT:
                if (gamepad_type.left_stick_above_dpad)
                    try_add_stick (LEFT);
                else
                    try_add_dpad ();
                break;
            case FACE_BOTTOM_LEFT:
                if (gamepad_type.left_stick_above_dpad)
                    try_add_dpad ();
                else
                    try_add_stick (LEFT);
                break;
            case FACE_TOP_RIGHT:
                if (!gamepad_type.right_stick_above_buttons)
                    try_add_face_buttons ();
                else if (gamepad_type.layout == NINTENDO_64)
                    try_add_c_buttons ();
                else
                    try_add_stick (RIGHT);
                break;
            case FACE_BOTTOM_RIGHT:
                if (gamepad_type.right_stick_above_buttons)
                    try_add_face_buttons ();
                else if (gamepad_type.layout == NINTENDO_64)
                    try_add_c_buttons ();
                else
                    try_add_stick (RIGHT);
                break;
            case POINTER:
                if (controller != null)
                    try_add_pointer (controller);
                if (global_controller != null)
                    try_add_pointer (global_controller);
                break;
        }

        var controls = get_possible_controls ();

        int max_n_controls = control_widgets.length;
        int max_from_layers = 0;

        foreach (var control in controls) {
            foreach (var layer in layers) {
                if (layer.bindings.has_binding_for_physical_control (control)) {
                    max_from_layers++;
                    break;
                }
            }
        }

        max_n_controls = int.max (max_n_controls, max_from_layers);

        for (int i = control_widgets.length; i < max_n_controls; i++)
            add_padding ();

        heading.xalign = (align == END) ? 1.0f : 0.0f;

        visible = (!autohide && heading.visible) || control_widgets.length > 0;
    }

    private void add_control (string? icon_name, string label, string? control_name) {
        if (control_name == null)
            return;

        var box = new Gtk.Box (HORIZONTAL, 12);
        if (align == START)
            box.halign = START;
        else
            box.halign = END;

        var prefix = new Gtk.Image.from_icon_name (icon_name ?? "a");

        prefix.add_css_class (
            icon_name.replace ("gamepad-", "").replace ("-symbolic", "")
        );

        if (control_name == null)
            prefix.add_css_class ("dimmed");

        if (align == START)
            box.append (prefix);

        if (control_name != null) {
            var binding_label = new IconLabel (control_name);
            binding_label.add_css_class ("numeric");
            box.append (binding_label);
        }

        if (align == END)
            box.append (prefix);

        append (box);
        control_widgets += box;
    }

    private void add_padding () {
        var box = new Gtk.Box (HORIZONTAL, 12);
        if (align == START)
            box.halign = START;
        else
            box.halign = END;

        var prefix = new Gtk.Image.from_icon_name ("a");

        box.append (prefix);

        box.opacity = 0;

        append (box);
        control_widgets += box;
    }

    private string? get_control_name (PlatformController controller, string id_with_qualifier) {
        var parts = id_with_qualifier.split (":");

        if (parts[0] == null)
            return null;

        var control = controller.get_control (parts[0]);
        if (control == null)
            return null;

        if (runner != null && !runner.get_control_enabled (player, control.id))
            return null;

        if (parts.length > 1)
            return control.get_name_for_qualifier (parts[1]);

        return control.name;
    }

    private void try_add_button (Gamepad.Button button, bool hide_when_missing = false) {
        if (!gamepad.has_button (button))
            return;

        string? control_name = null;

        if (button == HOME) {
            control_name = _("Open Menu");
        } else {
            foreach (var layer in layers) {
                if (!layer.active)
                    continue;

                string? id = layer.bindings.get_binding_for_button (button);
                if (id != null) {
                    control_name = get_control_name (controller, id);
                    break;
                }
            }

            if (control_name == null && bindings != null) {
                string? id = bindings.get_binding_for_button (button);
                if (id != null)
                    control_name = get_control_name (controller, id);

                if (control_name == null)
                    control_name = bindings.get_layer_name_for_button (button);
            }

            if (control_name == null && global_bindings != null) {
                string? id = global_bindings.get_binding_for_button (button);
                if (id != null)
                    control_name = get_control_name (global_controller, id);

                if (control_name == null)
                    control_name = global_bindings.get_layer_name_for_button (button);
            }
        }

        var icon_name = gamepad_type.get_button_icon_name (button);
        var name = gamepad_type.get_button_name (button);

        if (control_name == null && hide_when_missing)
            return;

        add_control (icon_name, name, control_name);
    }

    private void try_add_system (GamepadType.SystemPosition pos) {
        if (gamepad_type.select_position == pos)
            try_add_button (SELECT);
        if (gamepad_type.start_position == pos)
            try_add_button (START);
        if (gamepad_type.home_position == pos)
            try_add_button (HOME);
        if (gamepad_type.misc1_position == pos)
            try_add_button (MISC1);
        if (gamepad_type.misc2_position == pos)
            try_add_button (MISC2);
    }

    private void try_add_dpad () {
        if (!gamepad.has_dpad ())
            return;

        heading.label = gamepad_type.get_dpad_name ();
        heading.visible = true;

        var dpad_icon = gamepad_type.get_dpad_icon ();
        var dpad_name = gamepad_type.get_dpad_name ();

        foreach (var layer in layers) {
            if (!layer.active)
                continue;

            string? id = layer.bindings.get_binding_for_dpad ();
            if (id != null) {
                var control_name = get_control_name (controller, id);
                add_control (dpad_icon, dpad_name, control_name);
                return;
            }
        }

        if (bindings != null) {
            string? id = bindings.get_binding_for_dpad ();
            if (id != null) {
                var control_name = get_control_name (controller, id);
                add_control (dpad_icon, dpad_name, control_name);
                return;
            }
        }

        if (global_bindings != null) {
            string? id = global_bindings.get_binding_for_dpad ();
            if (id != null) {
                var control_name = get_control_name (global_controller, id);
                add_control (dpad_icon, dpad_name, control_name);
                return;
            }
        }

        try_add_button (UP);
        try_add_button (LEFT);
        try_add_button (RIGHT);
        try_add_button (DOWN);
    }

    private void try_add_face_buttons () {
        heading.label = _("Face Buttons");
        heading.visible = true;

        switch (gamepad_type.layout) {
            case STANDARD:
                try_add_button (NORTH);
                try_add_button (WEST);
                try_add_button (EAST);
                try_add_button (SOUTH);
                break;
            case NINTENDO_64:
                try_add_button (GamepadLayoutNintendo64.Button.B.get_button ());
                try_add_button (GamepadLayoutNintendo64.Button.A.get_button ());
                break;
            case SEGA:
                try_add_button (GamepadLayoutSega.Button.A.get_button ());
                try_add_button (GamepadLayoutSega.Button.B.get_button ());
                try_add_button (GamepadLayoutSega.Button.C.get_button ());
                try_add_button (GamepadLayoutSega.Button.X.get_button ());
                try_add_button (GamepadLayoutSega.Button.Y.get_button ());
                try_add_button (GamepadLayoutSega.Button.Z.get_button ());
                break;
            default:
                assert_not_reached ();
        }
    }

    private void try_add_c_buttons () {
        heading.label = _("C Buttons");
        heading.visible = true;

        assert (gamepad_type.layout == NINTENDO_64);

        try_add_button (GamepadLayoutNintendo64.Button.C_UP.get_button ());
        try_add_button (GamepadLayoutNintendo64.Button.C_LEFT.get_button ());
        try_add_button (GamepadLayoutNintendo64.Button.C_RIGHT.get_button ());
        try_add_button (GamepadLayoutNintendo64.Button.C_DOWN.get_button ());
    }

    private void try_add_trigger (Gamepad.Trigger trigger) {
        if (!gamepad.has_trigger (trigger))
            return;

        string? control_name = null;

        foreach (var layer in layers) {
            if (!layer.active)
                continue;

            string? id = layer.bindings.get_binding_for_trigger (trigger);
            if (id != null) {
                control_name = get_control_name (controller, id);
                break;
            }
        }

        if (control_name == null && bindings != null) {
            string? id = bindings.get_binding_for_trigger (trigger);
            if (id != null)
                control_name = get_control_name (controller, id);

            if (control_name == null)
                control_name = bindings.get_layer_name_for_trigger (trigger);
        }

        if (control_name == null && global_bindings != null) {
            string? id = global_bindings.get_binding_for_trigger (trigger);
            if (id != null)
                control_name = get_control_name (global_controller, id);

            if (control_name == null)
                control_name = global_bindings.get_layer_name_for_trigger (trigger);
        }

        var icon_name = gamepad_type.get_trigger_icon_name (trigger);
        var name = gamepad_type.get_trigger_name (trigger);

        add_control (icon_name, name, control_name);
    }

    private void try_add_stick (Gamepad.Stick stick) {
        if (!gamepad_type.has_stick (stick))
            return;

        heading.label = gamepad_type.get_stick_name (stick);
        heading.visible = true;

        bool found_stick = false;

        foreach (var layer in layers) {
            if (!layer.active)
                continue;

            string? id = layer.bindings.get_binding_for_stick (stick);
            if (id != null) {
                try_add_stick_for_controller (stick, id, controller);
                found_stick = true;
                break;
            }
        }

        if (!found_stick && bindings != null) {
            string? id = bindings.get_binding_for_stick (stick);
            if (id != null) {
                try_add_stick_for_controller (stick, id, controller);
                found_stick = true;
            }
        }

        if (!found_stick && global_bindings != null) {
            string? id = global_bindings.get_binding_for_stick (stick);
            if (id != null) {
                try_add_stick_for_controller (stick, id, controller);
                found_stick = true;
            }
        }

        try_add_button (stick.get_button (), true);
    }

    private void try_add_stick_for_controller (Gamepad.Stick stick, string id, PlatformController controller) {
        var id_parts = id.split ("|");

        if (id_parts.length == 1) {
            var control_name = get_control_name (controller, id);
            if (control_name == null)
                return;

            var icon_name = gamepad_type.get_stick_icon (stick);
            var name = gamepad_type.get_stick_name (stick);

            add_control (icon_name, name, control_name);
        }

        if (id_parts.length == InputDirection.N_DIRECTIONS) {
            InputDirection[] dirs = { UP, LEFT, RIGHT, DOWN };

            foreach (var dir in dirs) {
                var control_name = get_control_name (controller, id_parts[dir]);
                if (control_name == null)
                    continue;

                var icon_name = gamepad_type.get_stick_icon_for_direction (stick, dir);
                var name = dir.get_display_name ();

                add_control (icon_name, name, control_name);
            }
        }
    }

    private void try_add_pointer (PlatformController controller) {
        heading.label = _("Pointer");
        heading.visible = true;

        var screens = controller.list_screens ();
        foreach (int screen_id in screens) {
            var control = controller.get_for_screen (screen_id);
            if (control == null)
                continue;

            add_control ("pointer-input-symbolic", _("Pointer"), control.name);
        }
    }

    public void set_layers (GamepadBindings[] layers, int[] active_layers) {
        this.layers = {};

        for (int i = 0; i < layers.length; i++) {
            var data = new LayerData (layers[i]);
            this.layers += data;
        }

        foreach (var i in active_layers)
            this.layers[i].active = true;

        rebuild_ui ();
    }

    public void set_layer_active (int i, bool active) {
        layers[i].active = active;

        rebuild_ui ();
    }
}

[GtkTemplate (ui = "/app/drey/Highscore/display/overlay-menu/controls/controls-preview-gamepad.ui")]
public class Highscore.ControlsPreviewGamepad : Adw.Bin {
    public Game? game { get; construct; }
    public Platform platform { get; construct; }
    public Runner? runner { get; construct; }
    public uint player { get; construct; }
    public Gamepad gamepad { get; construct; }
    public string controller_type { get; set; }
    public GamepadType gamepad_type { get; set; }

    [GtkChild]
    private unowned GamepadDiagram diagram;

    [GtkChild]
    private unowned ControlsPreviewGamepadSection top_left_section;
    [GtkChild]
    private unowned ControlsPreviewGamepadSection top_right_section;
    [GtkChild]
    private unowned ControlsPreviewGamepadSection face_top_left_section;
    [GtkChild]
    private unowned ControlsPreviewGamepadSection face_top_right_section;
    [GtkChild]
    private unowned ControlsPreviewGamepadSection face_bottom_left_section;
    [GtkChild]
    private unowned ControlsPreviewGamepadSection face_bottom_right_section;
    [GtkChild]
    private unowned ControlsPreviewGamepadSection system_top_left_section;
    [GtkChild]
    private unowned ControlsPreviewGamepadSection system_top_right_section;
    [GtkChild]
    private unowned ControlsPreviewGamepadSection system_bottom_left_section;
    [GtkChild]
    private unowned ControlsPreviewGamepadSection system_bottom_right_section;
    [GtkChild]
    private unowned ControlsPreviewGamepadSection back_left_section;
    [GtkChild]
    private unowned ControlsPreviewGamepadSection back_right_section;
    [GtkChild]
    private unowned ControlsPreviewGamepadSection pointer_section;

    private PlatformControllerSet controller_set;
    private ControlsPreviewGamepadSection[] sections;

    private class LayerData {
        public GamepadBindings bindings;
        public Gamepad.Button? button;
        public Gamepad.Trigger? trigger;
        public bool active;

        public LayerData (GamepadBindings bindings, Gamepad.Button? button, Gamepad.Trigger? trigger) {
            this.bindings = bindings;
            this.button = button;
            this.trigger = trigger;
        }
    }

    private LayerData[] layers;

    public ControlsPreviewGamepad (Game? game, Platform platform, Gamepad gamepad, Runner? runner, uint player) {
        Object (game: game, platform: platform, gamepad: gamepad, runner: runner, player: player);
    }

    construct {
        sections = {};
        sections += top_left_section;
        sections += top_right_section;
        sections += face_top_left_section;
        sections += face_top_right_section;
        sections += face_bottom_left_section;
        sections += face_bottom_right_section;
        sections += system_top_left_section;
        sections += system_top_right_section;
        sections += system_bottom_left_section;
        sections += system_bottom_right_section;
        sections += back_left_section;
        sections += back_right_section;
        sections += pointer_section;

        gamepad.bind_property (
            "gamepad-type", this, "gamepad-type", SYNC_CREATE
        );

        diagram.gamepad = gamepad;

        bind_property (
            "gamepad-type", diagram, "gamepad-type", SYNC_CREATE
        );

        controller_set = platform.create_controller_set (game);

        controller_type = controller_set.default_controller;

        foreach (var section in sections) {
            section.game = game;
            section.gamepad = gamepad;
            section.runner = runner;
            section.player = player;

            bind_property (
                "gamepad-type", section, "gamepad-type", SYNC_CREATE
            );
        }

        notify["controller-type"].connect (() => {
            update_layers ();
            update_ui ();
        });

        notify["gamepad-type"].connect (() => {
            update_layers ();
            update_ui ();
        });

        if (runner != null)
            runner.controls_enabled_changed.connect (update);

        gamepad.button_pressed.connect (button_pressed_cb);
        gamepad.button_released.connect (button_released_cb);
        gamepad.trigger_moved.connect (trigger_moved_cb);

        var watcher = ControlsWatcher.get_instance ();
        watcher.controls_changed.connect (controls_changed_cb);

        if (game != null)
            watcher.game_controls_changed.connect (game_controls_changed_cb);

        update_layers ();
        update_ui ();
    }

    ~ControlsPreviewGamepad () {
        if (runner != null)
            runner.controls_enabled_changed.disconnect (update);

        gamepad.button_pressed.disconnect (button_pressed_cb);
        gamepad.button_released.disconnect (button_released_cb);
        gamepad.trigger_moved.disconnect (trigger_moved_cb);

        var watcher = ControlsWatcher.get_instance ();
        watcher.controls_changed.disconnect (controls_changed_cb);

        if (game != null)
            watcher.game_controls_changed.disconnect (game_controls_changed_cb);
    }

    static construct {
        set_css_name ("controls-preview-gamepad");
    }

    private void controls_changed_cb (string id) {
        if (id == controller_type)
            update ();
    }

    private void game_controls_changed_cb (Game game, string id) {
        if (game == this.game)
            controls_changed_cb (id);
    }

    private void update () {
        update_layers ();
        update_ui ();

        foreach (var section in sections)
            section.rebuild_ui ();
    }

    private void update_layers () {
        layers = {};

        var global_controller = controller_set.global_controller;
        PlatformController controller = null;
        if (controller_type != null)
            controller = controller_set.get_controller (controller_type);

        GamepadBindings? bindings, global_bindings;

        if (global_controller != null)
            global_bindings = global_controller.get_gamepad_bindings (gamepad);
        else
            global_bindings = null;

        if (controller != null)
            bindings = controller.get_gamepad_bindings (gamepad);
        else
            bindings = null;

        GamepadBindings[] layer_bindings = {};
        int[] active_layers = {};

        if (bindings != null) {
            foreach (var l in bindings.list_layers ()) {
                var layer_data = new LayerData (l.bindings, l.button, l.trigger);

                if (l.button != null)
                    layer_data.active |= gamepad.get_button_pressed (l.button);

                if (l.trigger != null) {
                    double pressure = gamepad.get_trigger_pressure (l.trigger);
                    layer_data.active |= pressure > PlayerInputHandler.TRIGGER_THRESHOLD;
                }

                if (layer_data.active)
                    active_layers += layers.length;

                layers += layer_data;
                layer_bindings += l.bindings;
            }
        }

        if (global_bindings != null) {
            foreach (var l in global_bindings.list_layers ()) {
                var layer_data = new LayerData (l.bindings, l.button, l.trigger);

                if (l.button != null)
                    layer_data.active |= gamepad.get_button_pressed (l.button);

                if (l.trigger != null) {
                    double pressure = gamepad.get_trigger_pressure (l.trigger);
                    layer_data.active |= pressure > PlayerInputHandler.TRIGGER_THRESHOLD;
                }

                if (layer_data.active)
                    active_layers += layers.length;

                layers += layer_data;
                layer_bindings += l.bindings;
            }
        }

        foreach (var section in sections)
            section.set_layers (layer_bindings, active_layers);
    }

    private void update_ui () {
        update_dimming ();

        foreach (var section in sections) {
            section.controller_set = controller_set;
            section.controller_type = controller_type;
        }
    }

    private bool has_control (PlatformController controller, string? id_with_qualifier) {
        if (id_with_qualifier == null)
            return false;

        var parts = id_with_qualifier.split (":");
        if (parts[0] == null)
            return false;

        var control = controller.get_control (parts[0]);
        if (control == null)
            return false;

        if (runner != null && !runner.get_control_enabled (player, control.id))
            return false;

        return true;
    }

    private bool has_dpad (PlatformController controller, GamepadBindings bindings) {
        var dpad_binding = bindings.get_binding_for_dpad ();
        if (has_control (controller, dpad_binding))
            return true;

        dpad_binding = bindings.get_binding_for_button (UP);
        if (has_control (controller, dpad_binding))
            return true;

        dpad_binding = bindings.get_binding_for_button (DOWN);
        if (has_control (controller, dpad_binding))
            return true;

        dpad_binding = bindings.get_binding_for_button (LEFT);
        if (has_control (controller, dpad_binding))
            return true;

        dpad_binding = bindings.get_binding_for_button (RIGHT);
        if (has_control (controller, dpad_binding))
            return true;

        return false;
    }

    private bool has_stick (
        PlatformController controller,
        GamepadBindings bindings,
        Gamepad.Stick stick
    ) {
        var binding = bindings.get_binding_for_stick (stick);
        if (binding == null)
            return false;

        var parts = binding.split ("|");

        if (parts.length == 1 && has_control (controller, binding))
            return true;

        if (parts.length == InputDirection.N_DIRECTIONS) {
            bool found_stick = false;

            foreach (var part in parts) {
                if (has_control (controller, part)) {
                    found_stick = true;
                    break;
                }
            }

            if (found_stick)
                return true;
        }

        return false;
    }

    private void update_dimming () {
        if (gamepad == null || controller_set == null)
            return;

        var global_controller = controller_set.global_controller;
        PlatformController controller = null;
        if (controller_type != null)
            controller = controller_set.get_controller (controller_type);

        GamepadBindings? bindings, global_bindings;

        if (global_controller != null)
            global_bindings = global_controller.get_gamepad_bindings (gamepad);
        else
            global_bindings = null;

        if (controller != null)
            bindings = controller.get_gamepad_bindings (gamepad);
        else
            bindings = null;

        string[] dimmed_controls = {};

        {
            bool found_dpad = false;

            if (bindings != null && has_dpad (controller, bindings))
                found_dpad = true;

            if (!found_dpad && global_bindings != null &&
                has_dpad (global_controller, global_bindings)) {
                found_dpad = true;
            }

            if (!found_dpad) {
                for (int i = layers.length - 1; i >= 0; i--) {
                    var layer = layers[i];

                    if (!layer.active)
                        continue;

                    if (controller != null && has_dpad (controller, bindings)) {
                        found_dpad = true;
                        break;
                    }

                    if (global_controller != null && has_dpad (global_controller, bindings)) {
                        found_dpad = true;
                        break;
                    }
                }
            }

            if (!found_dpad)
                dimmed_controls += "dpad";
        }

        foreach (var button in Gamepad.Button.all ()) {
            if (button == UP || button == DOWN || button == LEFT || button == RIGHT)
                continue;

            if (button == HOME)
                continue;

            if (bindings != null) {
                var id = bindings.get_binding_for_button (button);
                if (has_control (controller, id))
                    continue;

                if (bindings.get_layer_for_button (button) != null)
                    continue;
            }

            if (global_bindings != null) {
                var id = global_bindings.get_binding_for_button (button);
                if (has_control (global_controller, id))
                    continue;

                if (global_bindings.get_layer_for_button (button) != null)
                    continue;
            }

            bool found_button = false;

            for (int i = layers.length - 1; i >= 0; i--) {
                var layer = layers[i];

                if (!layer.active)
                    continue;

                var id = layer.bindings.get_binding_for_button (button);

                if (controller != null && has_control (controller, id)) {
                    found_button = true;
                    break;
                }

                if (global_controller != null && has_control (global_controller, id)) {
                    found_button = true;
                    break;
                }
            }

            if (found_button)
                continue;

            var id = gamepad_type.get_button_id (button);
            if (id == null)
                continue;

            dimmed_controls += id;
        }

        foreach (var trigger in Gamepad.Trigger.all ()) {
            if (bindings != null) {
                var id = bindings.get_binding_for_trigger (trigger);
                if (has_control (controller, id))
                    continue;

                if (bindings.get_layer_for_trigger (trigger) != null)
                    continue;
            }

            if (global_bindings != null) {
                var id = global_bindings.get_binding_for_trigger (trigger);
                if (has_control (global_controller, id))
                    continue;

                if (global_bindings.get_layer_for_trigger (trigger) != null)
                    continue;
            }

            bool found_trigger = false;

            for (int i = layers.length - 1; i >= 0; i--) {
                var layer = layers[i];

                if (!layer.active)
                    continue;

                var id = layer.bindings.get_binding_for_trigger (trigger);

                if (controller != null && has_control (controller, id)) {
                    found_trigger = true;
                    break;
                }

                if (global_controller != null && has_control (global_controller, id)) {
                    found_trigger = true;
                    break;
                }
            }

            if (found_trigger)
                continue;

            var id = gamepad_type.get_trigger_id (trigger);
            if (id == null)
                continue;

            dimmed_controls += id;
        }

        foreach (var stick in Gamepad.Stick.all ()) {
            if (bindings != null && has_stick (controller, bindings, stick))
                continue;

            if (global_bindings != null && has_stick (global_controller, global_bindings, stick))
                continue;

            bool found_stick = false;

            for (int i = layers.length - 1; i >= 0; i--) {
                var layer = layers[i];

                if (!layer.active)
                    continue;

                if (controller != null && has_stick (controller, layer.bindings, stick)) {
                    found_stick = true;
                    break;
                }

                if (global_controller != null && has_stick (global_controller, layer.bindings, stick)) {
                    found_stick = true;
                    break;
                }
            }

            if (found_stick)
                continue;

            var id = gamepad_type.get_stick_id (stick);
            if (id == null)
                continue;

            dimmed_controls += id;
        }

        diagram.set_dimmed_controls (dimmed_controls);
    }

    private LayerData? find_layer_for_button (Gamepad.Button button, out int index) {
        for (int i = 0; i < layers.length; i++) {
            var layer = layers[i];
            if (layer.button == button) {
                index = i;
                return layer;
            }
        }

        index = -1;
        return null;
    }

    private LayerData? find_layer_for_trigger (Gamepad.Trigger trigger, out int index) {
        for (int i = 0; i < layers.length; i++) {
            var layer = layers[i];
            if (layer.trigger == trigger) {
                index = i;
                return layer;
            }
        }

        index = -1;
        return null;
    }

    private void button_pressed_cb (Gamepad.Button button) {
        int index;
        var layer = find_layer_for_button (button, out index);
        if (layer == null)
            return;

        layer.active = true;

        update_dimming ();

        foreach (var section in sections)
            section.set_layer_active (index, true);
    }

    private void button_released_cb (Gamepad.Button button) {
        int index;
        var layer = find_layer_for_button (button, out index);
        if (layer == null)
            return;

        layer.active = false;

        update_dimming ();

        foreach (var section in sections)
            section.set_layer_active (index, false);
    }

    private void trigger_moved_cb (Gamepad.Trigger trigger) {
        int index;
        var layer = find_layer_for_trigger (trigger, out index);
        if (layer == null)
            return;

        var pressure = gamepad.get_trigger_pressure (trigger);
        bool active = pressure > PlayerInputHandler.TRIGGER_THRESHOLD;

        if (active == layer.active)
            return;

        layer.active = active;

        update_dimming ();

        foreach (var section in sections)
            section.set_layer_active (index, layer.active);
    }
}
