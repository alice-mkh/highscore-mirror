// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/input/gamepad/gamepad-hint-bar.ui")]
public class Highscore.GamepadHintBar : Adw.Bin {
    [GtkChild]
    private unowned Gtk.ActionBar action_bar;
    [GtkChild]
    private unowned Gtk.Button select_btn;
    [GtkChild]
    private unowned Gtk.Box select_icons;
    [GtkChild]
    private unowned Gtk.Label select_label;
    [GtkChild]
    private unowned Gtk.Button cancel_btn;
    [GtkChild]
    private unowned Gtk.Box cancel_icons;
    [GtkChild]
    private unowned Gtk.Label cancel_label;

    private bool _animate = true;
    public bool animate {
        get { return _animate; }
        set {
            if (animate == value)
                return;

            _animate = value;

            if (animate) {
                action_bar.revealed = visible;
                visible = true;
            } else {
                visible = action_bar.revealed;
                action_bar.revealed = true;
            }
        }
    }

    private BindingGroup controller_bindings;

    private GamepadController? _controller;
    public GamepadController? controller {
        get { return _controller; }
        set {
            if (controller == value)
                return;

            if (controller != null) {
                controller.buttons_changed.disconnect (update_ui);

                set_revealed (false);
            }

            _controller = value;

            if (controller != null) {
                controller.buttons_changed.connect (update_ui);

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
            "select-label", select_btn, "visible", SYNC_CREATE, string_is_not_empty
        );

        controller_bindings.bind_property (
            "cancel-label", cancel_label, "label", SYNC_CREATE
        );

        controller_bindings.bind_property (
            "cancel-label", cancel_btn, "visible", SYNC_CREATE, string_is_not_empty
        );

        bind_property ("controller", controller_bindings, "source", DEFAULT);
    }

    ~GamepadHintBar () {
        if (controller != null)
            controller.buttons_changed.disconnect (update_ui);
    }

    private static bool string_is_not_empty (Binding binding, Value from_value, ref Value to_value) {
        var str = from_value.get_string ();
        to_value = (str != "");
        return true;
    }

    private void update_ui () {
        var gamepad = controller.main_gamepad;
        if (gamepad == null) {
            set_revealed (false);
            return;
        }

        setup_icons (select_icons, controller.get_select_icon_names ());
        setup_icons (cancel_icons, controller.get_cancel_icon_names ());

        set_revealed (true);
    }

    private void setup_icons (Gtk.Box box, string[] icon_names) {
        while (box.get_first_child () != null)
            box.remove (box.get_first_child ());

        for (int i = 0; i < icon_names.length; i++) {
            if (i > 0) {
                var label = new Gtk.Label ("/");
                label.add_css_class ("dimmed");
                box.append (label);
            }

            var icon = new Gtk.Image.from_icon_name (icon_names[i]);

            icon.add_css_class ("gamepad-icon");
            icon.add_css_class (
                icon.icon_name.replace ("gamepad-", "").replace ("-symbolic", "")
            );

            box.append (icon);
        }
    }

    [GtkCallback]
    private void select_click_cb () {
        controller.select ();
    }

    [GtkCallback]
    private void cancel_click_cb () {
        controller.cancel ();
    }

    private void set_revealed (bool revealed) {
        if (animate)
            action_bar.revealed = revealed;
        else
            visible = revealed;
    }
}
