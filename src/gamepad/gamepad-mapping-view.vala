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
            } else {
                editor = new GamepadMappingEditor (gamepad);

                modified_cb_id = editor.notify["modified"].connect (() => {
                    notify_property ("modified");
                });

                var t = gamepad.gamepad_type;

                if (t != null) {
                    uint n = type_dropdown.model.get_n_items ();
                    uint index = Gtk.INVALID_LIST_POSITION;

                    for (uint i = 0; i < n; i++) {
                        var tt = type_dropdown.model.get_item (i) as GamepadType;
                        if (tt == t) {
                            index = i;
                            break;
                        }
                    }

                    type_dropdown.selected = index;
                }
            }
        });

        notify["gamepad-type"].connect (() => {
            if (gamepad_type == null)
                return;

            gamepad.gamepad_type = gamepad_type;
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

        layout_view.stick_clicked.connect ((stick, x, y) => {
            if (editor == null)
                return;

            show_popover (new GamepadMapStickPopover (editor, gamepad_type, stick), x, y);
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
