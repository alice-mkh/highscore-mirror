// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/gamepad/gamepad-mapping-view.ui")]
public class Highscore.GamepadMappingView : Adw.Bin {
    public Gamepad? gamepad { get; set; }
    public GamepadType gamepad_type { get; set; }

    [GtkChild]
    private unowned Gtk.DropDown type_dropdown;
    [GtkChild]
    private unowned GamepadLayoutView layout_view;

    private GamepadMappingEditor? editor;
    private Settings settings;

    private ulong modified_cb_id;

    public bool modified {
        get { return editor.modified; }
    }

    construct {
        type_dropdown.model = GamepadType.list_types ();
        type_dropdown.bind_property ("selected-item", this, "gamepad-type", SYNC_CREATE);

        bind_property ("gamepad",      layout_view, "gamepad",      DEFAULT);
        bind_property ("gamepad-type", layout_view, "gamepad-type", SYNC_CREATE);

        notify["gamepad"].connect (() => {
            if (modified_cb_id > 0) {
                editor.disconnect (modified_cb_id);
                modified_cb_id = 0;
            }

            if (gamepad == null) {
                editor = null;
                settings = null;
            } else {
                editor = new GamepadMappingEditor (gamepad);

                modified_cb_id = editor.notify["modified"].connect (() => {
                    notify_property ("modified");
                });

                settings = gamepad.create_settings ();

                uint index;
                var t = GamepadType.from_id (settings.get_string ("type"), out index);
                if (t != null)
                    type_dropdown.selected = index;
            }
        });

        notify["gamepad-type"].connect (() => {
            if (gamepad_type == null)
                return;

            settings.set_string ("type", gamepad_type.id);
        });

        layout_view.button_clicked.connect ((button, x, y) => {
            if (editor == null)
                return;

            show_popover (new GamepadMapButtonPopover (editor, gamepad_type, button), x, y);
        });

        layout_view.dpad_clicked.connect ((x, y) => {
            if (editor == null)
                return;

            show_popover (new GamepadMapDpadPopover (editor, gamepad_type), x, y);
        });

        layout_view.analog_clicked.connect ((analog, x, y) => {
            if (editor == null)
                return;

            show_popover (new GamepadMapAnalogPopover (editor, gamepad_type, analog), x, y);
        });
    }

    private void show_popover (GamepadMapPopover popover, double x, double y) {
        popover.closed.connect (() => {
            popover.disconnect_gamepad ();
            popover.unparent ();
        });

        Graphene.Point point = {};
        assert (layout_view.compute_point (this, { (float) x,  (float) y }, out point));

        popover.set_parent (this);
        popover.set_pointing_to ({ (int) point.x, (int) point.y, 0, 0 });
        popover.popup ();
    }

    public void reset () {
        editor.reset_mapping ();
    }
}
