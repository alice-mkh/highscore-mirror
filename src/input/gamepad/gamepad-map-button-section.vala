// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadMapButtonSection : Adw.Bin {
    public const double DEADZONE = 0.5;

    public signal void save_and_close ();

    public GamepadMappingEditor editor { get; construct; }
    public Gamepad.Button button { get; construct; }
    public string icon_name { get; construct; }
    public string label { get; construct; }

    private unowned Gtk.Button unset_btn;

    public GamepadMapButtonSection (
        GamepadMappingEditor editor,
        Gamepad.Button button,
        string icon_name,
        string label
    ) {
        Object (editor: editor, button: button, icon_name: icon_name, label: label);
    }

    construct {
        var box = new Gtk.Box (VERTICAL, 18) {
            margin_top = 12,
            margin_bottom = 6,
            margin_start = 6,
            margin_end = 6,
        };

        var icon = new Gtk.Image.from_icon_name (icon_name) {
            pixel_size = 48,
        };
        icon.add_css_class ("dimmed");
        box.append (icon);

        box.append (new IconLabel (label));

        child = box;

        var unset_btn = new Gtk.Button.with_mnemonic (_("_Unset"));
        unset_btn.visible = editor.has_binding (button.get_sdl_name ());
        unset_btn.add_css_class ("destructive-action");
        box.append (unset_btn);

        unset_btn.clicked.connect (unset_clicked_cb);

        this.unset_btn = unset_btn;
    }

    private void unset_clicked_cb () {
        editor.unmap (button.get_sdl_name ());
        unset_btn.visible = false;
        save_and_close ();
    }

    public void button_pressed_cb (uint index) {
    }

    public void button_released_cb (uint index) {
        editor.map_to_button (button.get_sdl_name (), index);
        unset_btn.visible = true;
        save_and_close ();
    }

    public void absolute_axis_changed_cb (uint index, double value) {
        if (-DEADZONE < value < DEADZONE)
            return;

        editor.map_to_axis (
            button.get_sdl_name (), index, value > 0 ? 1 : -1
        );
        unset_btn.visible = true;
        save_and_close ();
    }

    public void hat_axis_changed_cb (uint index, int8 value) {
        if (value == 0)
            return;

        editor.map_to_hat (button.get_sdl_name (), index, value);
        unset_btn.visible = true;
        save_and_close ();
    }
}
