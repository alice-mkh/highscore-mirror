// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/input/gamepad/gamepad-preferences-view.ui")]
public class Highscore.GamepadPreferencesView : Adw.Bin {
    private Gamepad? _gamepad;
    public Gamepad? gamepad {
        get { return _gamepad; }
        set {
            if (gamepad == value)
                return;

            _gamepad = value;

            if (gamepad != null) {
                gamepad.notify["device"].disconnect (update_editor);
                gamepad.notify["modified"].disconnect (notify_modified_cb);
            }

            gamepad_bindings.source = gamepad;

            if (gamepad != null) {
                gamepad.notify["device"].connect (update_editor);
                gamepad.notify["modified"].connect (notify_modified_cb);

                notify_property ("supports-mapping");
            }

            update_editor ();
        }
    }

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
    }

    static construct {
        install_action (
            "gamepad.select-type", null,
            (Gtk.WidgetActionActivateFunc) select_type_cb
        );
    }

    private void select_type_cb () {
        var page = new GamepadTypePage (gamepad);

        bind_property (
            "gamepad-type", page, "gamepad-type", SYNC_CREATE | BIDIRECTIONAL
        );

        WidgetUtils.push_page (this, page);
    }

    [GtkCallback]
    private void button_clicked_cb (Gamepad.Button button, Graphene.Rect bounds) {
        if (editor == null)
            return;

        show_popover (new GamepadMapButtonPopover (editor, gamepad_type, button), bounds);
    }

    [GtkCallback]
    private void dpad_clicked_cb (Graphene.Rect bounds) {
        if (editor == null)
            return;

        show_popover (new GamepadMapDpadPopover (editor, gamepad_type), bounds);
    }

    [GtkCallback]
    private void trigger_clicked_cb (Gamepad.Trigger trigger, Graphene.Rect bounds) {
        if (editor == null)
            return;

        show_popover (new GamepadMapTriggerPopover (editor, gamepad_type, trigger), bounds);
    }

    [GtkCallback]
    private void stick_clicked_cb (Gamepad.Stick stick, Graphene.Rect bounds) {
        if (editor == null)
            return;

        show_popover (new GamepadMapStickPopover (editor, gamepad_type, stick), bounds);
    }

    private void update_editor () {
        if (editor != null)
            editor.notify["modified"].disconnect (notify_modified_cb);

        if (gamepad != null && gamepad.device != null && supports_mapping)
            editor = new GamepadMappingEditor (gamepad);
        else
            editor = null;

        if (editor != null)
            editor.notify["modified"].connect (notify_modified_cb);

        notify_property ("modified");

        diagram.sensitive = (gamepad != null && gamepad.device != null);
        diagram.interactive = (editor != null);
        hint_label.visible = (editor != null);
        connect_label.visible = (editor == null);
    }

    private void show_popover (GamepadMapPopover popover, Graphene.Rect bounds) {
        popover.closed.connect (popover_closed_cb);

        Graphene.Point start = bounds.get_top_left ();
        Graphene.Point end = bounds.get_bottom_right ();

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

    private void notify_modified_cb () {
        notify_property ("modified");
    }

    private void popover_closed_cb (Gtk.Popover popover) {
        var gamepad_popover = popover as GamepadMapPopover;

        gamepad_popover.disconnect_gamepad ();
        popover.unparent ();
        diagram.active_control = null;
    }

    public void reset () {
        if (supports_mapping)
            editor.reset_mapping ();
        gamepad.reset_type ();
        gamepad.reset_name ();
    }
}
