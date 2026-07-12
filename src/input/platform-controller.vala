// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlatformController : Object {
    public signal void bindings_changed ();

    public Hs.Platform platform { get; construct; }
    public Game? game { get; construct; }
    public string id { get; construct; }
    public string name { get; construct; }
    public string icon_name { get; construct; }
    public string? touch_overlay_name { get; set; }
    public string? diagram_name { get; set; }

    private ControlSection[] sections;
    private HashTable<string, ControlSection> id_to_section;
    private HashTable<string, ControlSection> control_id_to_section;
    private HashTable<int, Control> pointer_controls;

    private ControlsConfig config;

    public PlatformController (Hs.Platform platform, Game? game, string id, string name, string? icon_name = null) {
        string real_icon_name;

        if (icon_name != null) {
            real_icon_name = icon_name;
        } else {
            var register = PlatformRegister.get_instance ();
            real_icon_name = register.get_platform (platform).icon_name;
        }

        Object (platform: platform, game: game, id: id, name: name, icon_name: real_icon_name);

        sections = {};
        id_to_section = new HashTable<string, ControlSection> (str_hash, str_equal);
        control_id_to_section = new HashTable<string, ControlSection> (str_hash, str_equal);
        pointer_controls = new HashTable<int, Control> (direct_hash, direct_equal);

        touch_overlay_name = id;
        diagram_name = id;
    }

    construct {
        var watcher = ControlsWatcher.get_instance ();
        watcher.controls_changed.connect (controls_changed_cb);
        watcher.game_controls_changed.connect (game_controls_changed_cb);
    }

    ~PlatformController () {
        var watcher = ControlsWatcher.get_instance ();
        watcher.controls_changed.disconnect (controls_changed_cb);
        watcher.game_controls_changed.disconnect (game_controls_changed_cb);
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

    public void add_section (string id) requires (!(id in id_to_section)) {
        var section = new ControlSection (this, id);
        sections += section;
        id_to_section[id] = section;
    }

    public void add_sections (...) {
        var l = va_list ();

        while (true) {
            string? id = l.arg ();
            if (id == null)
                break;

            add_section (id);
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
        assert (section != null);

        control_id_to_section[control.id] = section;
        section.add_control (control);
    }

    public Control get_for_screen (int screen_id) {
        return pointer_controls[screen_id];
    }

    public void set_for_screen (int screen_id, Control control) requires (get_control (control.id) != null) {
        pointer_controls[screen_id] = control;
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

    public static uint hash (PlatformController controller) {
        return str_hash (controller.id);
    }

    public static bool equal (PlatformController a, PlatformController b) {
        if (a == b)
            return true;

        return str_equal (a.id, b.id);
    }

    public static int compare (PlatformController a, PlatformController b) {
        return a.name.collate (b.name);
    }
}
