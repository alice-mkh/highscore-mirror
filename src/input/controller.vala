// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Controller : Object {
    public const uint GLOBAL_PLAYER = uint.MAX;

    public signal void global_invalidated (string control_id);
    public signal void bindings_changed ();

    public Hs.Platform platform { get; construct; }
    public unowned Game? game { get; construct; }
    public unowned Runner? runner { get; construct; }
    public uint player { get; construct; }
    public string id { get; construct; }
    public string name { get; protected set; }
    public string icon_name { get; protected set; }
    public string? touch_overlay_name { get; protected set; }
    public string? diagram_name { get; protected set; }

    private ControlSection[] sections;
    private HashTable<string, ControlSection> id_to_section;
    private HashTable<string, ControlSection> control_id_to_section;
    private HashTable<int, Control> pointer_controls;

    private ControlsConfig config;

    private bool adding_global_controls;

    public Controller (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        var registry = PlatformRegistry.get_instance ();
        icon_name = registry.get_platform (platform).icon_name;

        touch_overlay_name = id;
        diagram_name = id;

        sections = {};
        id_to_section = new HashTable<string, ControlSection> (str_hash, str_equal);
        control_id_to_section = new HashTable<string, ControlSection> (str_hash, str_equal);
        pointer_controls = new HashTable<int, Control> (direct_hash, direct_equal);

        var watcher = ControlsWatcher.get_instance ();
        watcher.controls_changed.connect (controls_changed_cb);
        watcher.game_controls_changed.connect (game_controls_changed_cb);
    }

    ~Controller () {
        var watcher = ControlsWatcher.get_instance ();
        watcher.controls_changed.disconnect (controls_changed_cb);
        watcher.game_controls_changed.disconnect (game_controls_changed_cb);
    }

    protected override void constructed () {
        adding_global_controls = true;
        add_global_controls ();
        adding_global_controls = false;

        base.constructed ();
    }

    protected virtual void add_global_controls () {
        Shortcuts.add_shortcuts (this);
    }

    private void controls_changed_cb (string id) {
        if (id == this.id) {
            invalidate_config ();
            bindings_changed ();
        }
    }

    private void game_controls_changed_cb (Game? game, string id) {
        if (game == this.game && id == this.id) {
            invalidate_config ();
            bindings_changed ();
        }
    }

    public Control? get_control (string id) {
        var section = control_id_to_section[id];

        return section?.get_control (id);
    }

    public ControlSection? get_section (string id) {
        return id_to_section[id];
    }

    public ControlSection[] list_sections () {
        return sections;
    }

    public int[] list_screens () {
        var ret = new GenericArray<int> (pointer_controls.size ());

        foreach (int screen in pointer_controls.get_keys ())
            ret.add (screen);

        ret.sort ((a, b) => {
            if (a < b)
                return -1;
            if (a > b)
                return 1;
            return 0;
        });

        return ret.steal ();
    }

    public void add_control (string section_id, Control control) requires (get_control (control.id) == null) {
        var section = id_to_section[section_id];

        if (section == null) {
            section = new ControlSection (this, section_id);

            if (adding_global_controls)
                section.global = true;

            sections += section;
            id_to_section[section_id] = section;
        }

        control_id_to_section[control.id] = section;
        section.add_control (control);
    }

    public void add_controls (string section_id, Control first_control, ...) {
        add_control (section_id, first_control);

        var l = va_list ();

        while (true) {
            Control? control = l.arg ();
            if (control == null)
                break;

            add_control (section_id, control);
        }
    }

    public Control get_for_screen (int screen_id) {
        return pointer_controls[screen_id];
    }

    public void set_for_screen (int screen_id, Control control) requires (get_control (control.id) != null) {
        pointer_controls[screen_id] = control;
    }

    public void invalidate (string control_id) {
        var section = control_id_to_section[control_id];

        if (section.global)
            global_invalidated (control_id);

        if (runner != null) {
            if (player == GLOBAL_PLAYER)
                runner.input_buffer.modify_input_state (write_state_global);
            else
                runner.input_buffer.modify_input_state (write_state);
        }
    }

    protected virtual void write_state (Hs.InputState* state) {
    }

    protected virtual void write_state_global (Hs.InputState* state) {
    }

    public GamepadBindings get_gamepad_bindings (Gamepad gamepad) {
        ensure_config ();

        var bindings = config.get_bindings_for_gamepad (gamepad);
        if (bindings != null)
            return bindings;

        return config.get_default_gamepad_bindings (
            gamepad.gamepad_type.layout
        );
    }

    public KeyboardBindings get_keyboard_bindings () {
        ensure_config ();

        return config.get_keyboard_bindings ();
    }

    private void ensure_config () {
        if (config == null) {
            config = new ControlsConfig (id, game);
            config.load_all ();
        }
    }

    private void invalidate_config () {
        if (config == null)
            return;

        config.clear ();
        config.load_all ();
    }

    public string[] get_disabled_controls () {
        string[] ret = {};

        foreach (var section in sections) {
            foreach (var control in section.list_controls ()) {
                if (!control.enabled)
                    ret += control.id;
            }
        }

        return ret;
    }

    public static uint hash (Controller controller) {
        return str_hash (controller.id);
    }

    public static bool equal (Controller a, Controller b) {
        if (a == b)
            return true;

        return str_equal (a.id, b.id);
    }

    public static int compare (Controller a, Controller b) {
        return a.name.collate (b.name);
    }
}
