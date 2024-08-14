// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/gamepad/gamepad-hint-bar.ui")]
public class Highscore.GamepadHintBar : Adw.Bin {
    [GtkChild]
    private unowned Gtk.ActionBar action_bar;
    [GtkChild]
    private unowned Gtk.Box select_box;
    [GtkChild]
    private unowned Gtk.Image select_icon;
    [GtkChild]
    private unowned Gtk.Label select_label;
    [GtkChild]
    private unowned Gtk.Box cancel_box;
    [GtkChild]
    private unowned Gtk.Image cancel_icon;
    [GtkChild]
    private unowned Gtk.Label cancel_label;

    private BindingGroup controller_bindings;

    private GamepadController? _controller;
    public GamepadController? controller {
        get { return _controller; }
        set {
            if (controller == value)
                return;

            if (controller != null) {
                controller.notify["main-gamepad-type"].disconnect (update_ui);

                action_bar.revealed = false;
            }

            _controller = value;

            if (controller != null) {
                controller.notify["main-gamepad-type"].connect (update_ui);

                update_ui ();
            }
        }
    }

    construct {
        controller_bindings = new BindingGroup ();

        controller_bindings.bind_property (
            "select-label", select_label, "label", SYNC_CREATE
        );

        controller_bindings.bind_property (
            "select-label", select_box, "visible", SYNC_CREATE,
            (binding, from_value, ref to_value) => {
                var str = from_value.get_string ();
                to_value = (str != "");
                return true;
            }
        );

        controller_bindings.bind_property (
            "cancel-label", cancel_label, "label", SYNC_CREATE
        );

        controller_bindings.bind_property (
            "cancel-label", cancel_box, "visible", SYNC_CREATE,
            (binding, from_value, ref to_value) => {
                var str = from_value.get_string ();
                to_value = (str != "");
                return true;
            }
        );

        bind_property ("controller", controller_bindings, "source", DEFAULT);
    }

    private void update_ui () {
        var gamepad_type = controller.main_gamepad_type;

        if (gamepad_type == null) {
            action_bar.revealed = false;
            return;
        }

        select_icon.icon_name = gamepad_type.get_button_icon_name (
            gamepad_type.select_button
        );

        cancel_icon.icon_name = gamepad_type.get_button_icon_name (
            gamepad_type.cancel_button
        );

        action_bar.revealed = true;
    }
}
