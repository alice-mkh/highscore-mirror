// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/input/gamepad/gamepad-preferences-view.ui")]
public class Highscore.GamepadPreferencesView : Adw.Bin {
    public signal void push_page (Adw.NavigationPage page);

    public Gamepad? gamepad { get; set; }
    public GamepadType gamepad_type { get; set; }

    [GtkChild]
    private unowned Adw.SwitchRow enabled_row;
    [GtkChild]
    private unowned Adw.EntryRow name_row;
    [GtkChild]
    private unowned Adw.SwitchRow swap_select_cancel_row;
    [GtkChild]
    private unowned GamepadDiagram diagram;
    [GtkChild]
    private unowned Gtk.Label hint_label;
    [GtkChild]
    private unowned Gtk.Label connect_label;

    private GamepadMappingEditor? editor;

    private BindingGroup gamepad_bindings;

    private ulong device_cb_id;
    private ulong modified_cb_id;
    private ulong editor_modified_cb_id;

    public bool modified {
        get { return (editor != null && editor.modified) || gamepad.modified; }
    }

    public bool supports_mapping {
        get {
            if (gamepad != null)
                return gamepad.supports_mapping;

            return false;
        }
    }

    construct {
        gamepad_bindings = new BindingGroup ();

        gamepad_bindings.bind (
            "name", name_row,
            "text", SYNC_CREATE | BIDIRECTIONAL
        );
        gamepad_bindings.bind (
            "enabled", enabled_row,
            "active", SYNC_CREATE | BIDIRECTIONAL
        );
        gamepad_bindings.bind (
            "gamepad-type", this,
            "gamepad-type", SYNC_CREATE | BIDIRECTIONAL
        );
        gamepad_bindings.bind (
            "swap-select-cancel", swap_select_cancel_row,
            "active", SYNC_CREATE | BIDIRECTIONAL
        );

        bind_property ("gamepad",      diagram, "gamepad",      DEFAULT);
        bind_property ("gamepad-type", diagram, "gamepad-type", SYNC_CREATE);

        notify["gamepad"].connect (() => {
            if (device_cb_id > 0) {
                gamepad.disconnect (device_cb_id);
                device_cb_id = 0;
            }

            if (modified_cb_id > 0) {
                gamepad.disconnect (modified_cb_id);
                modified_cb_id = 0;
            }

            gamepad_bindings.source = gamepad;

            if (gamepad != null) {
                device_cb_id = gamepad.notify["device"].connect (update_editor);

                modified_cb_id = gamepad.notify["modified"].connect (() => {
                    notify_property ("modified");
                });

                notify_property ("supports-mapping");
            }

            update_editor ();
        });

        diagram.button_clicked.connect ((button, bounds) => {
            if (editor == null)
                return;

            show_popover (new GamepadMapButtonPopover (editor, gamepad_type, button), bounds);
        });

        diagram.dpad_clicked.connect (bounds => {
            if (editor == null)
                return;

            show_popover (new GamepadMapDpadPopover (editor, gamepad_type), bounds);
        });

        diagram.trigger_clicked.connect ((trigger, bounds) => {
            if (editor == null)
                return;

            show_popover (new GamepadMapTriggerPopover (editor, gamepad_type, trigger), bounds);
        });

        diagram.stick_clicked.connect ((stick, bounds) => {
            if (editor == null)
                return;

            show_popover (new GamepadMapStickPopover (editor, gamepad_type, stick), bounds);
        });
    }

    static construct {
        install_action ("gamepad.select-type", null, widget => {
            var self = widget as GamepadPreferencesView;
            var page = new GamepadTypePage (self.gamepad);

            self.bind_property (
                "gamepad-type", page, "gamepad-type", SYNC_CREATE | BIDIRECTIONAL
            );

            self.push_page (page);
        });
    }

    private void update_editor () {
        if (editor_modified_cb_id > 0) {
            editor.disconnect (editor_modified_cb_id);
            editor_modified_cb_id = 0;
        }

        if (gamepad != null && gamepad.device != null && supports_mapping)
            editor = new GamepadMappingEditor (gamepad);
        else
            editor = null;

        if (editor != null) {
            editor_modified_cb_id = editor.notify["modified"].connect (() => {
                notify_property ("modified");
            });
        }

        notify_property ("modified");

        diagram.sensitive = (gamepad != null && gamepad.device != null);
        diagram.interactive = (editor != null);
        hint_label.visible = (editor != null);
        connect_label.visible = (editor == null);
    }

    private void show_popover (GamepadMapPopover popover, Graphene.Rect bounds) {
        popover.closed.connect (() => {
            popover.disconnect_gamepad ();
            popover.unparent ();
            diagram.active_control = null;
        });

        Graphene.Point start = bounds.origin;
        Graphene.Point end = {
            bounds.origin.x + bounds.size.width,
            bounds.origin.y + bounds.size.height
        };

        assert (diagram.compute_point (this, start, out start));
        assert (diagram.compute_point (this, end, out end));

        popover.set_parent (this);
        popover.set_pointing_to ({
            (int) Math.floor (start.x),
            (int) Math.floor (start.y),
            (int) Math.ceil (end.x - start.x),
            (int) Math.ceil (end.y - start.y)
        });
        popover.popup ();

        diagram.active_control = popover.control_id;
    }

    public void reset () {
        if (supports_mapping)
            editor.reset_mapping ();
        gamepad.reset_type ();
        gamepad.reset_name ();
    }
}
