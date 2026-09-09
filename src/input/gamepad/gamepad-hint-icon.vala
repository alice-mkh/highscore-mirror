// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadHintIcon : Adw.Bin {
    private Gtk.Image icon;

    public enum HintType {
        PREV_PAGE,
        NEXT_PAGE,
    }

    private HintType _hint_type;
    public HintType hint_type {
        get { return _hint_type; }
        set {
            _hint_type = value;

            update_ui ();
        }
    }

    private unowned GamepadController? _controller;
    public unowned GamepadController? controller {
        get { return _controller; }
        set {
            if (controller == value)
                return;

            if (controller != null) {
                controller.buttons_changed.disconnect (update_ui);

                visible = false;
            }

            _controller = value;

            if (controller != null) {
                controller.buttons_changed.connect (update_ui);

                update_ui ();
            }
        }
    }

    construct {
        icon = new Gtk.Image ();

        icon.add_css_class ("gamepad-icon");

        child = icon;
    }

    ~GamepadHintIcon () {
        if (controller != null)
            controller.buttons_changed.disconnect (update_ui);
    }

    private void update_ui () {
        if (controller == null) {
            visible = false;
            return;
        }

        var gamepad = controller.main_gamepad;
        if (gamepad == null) {
            visible = false;
            return;
        }

        if (icon.icon_name != null) {
            icon.remove_css_class (
                icon.icon_name.replace ("gamepad-", "").replace ("-symbolic", "")
            );
        }

        switch (hint_type) {
            case PREV_PAGE:
                icon.icon_name = controller.get_prev_page_icon_name ();
                break;
            case NEXT_PAGE:
                icon.icon_name = controller.get_next_page_icon_name ();
                break;
        }

        icon.add_css_class (
            icon.icon_name.replace ("gamepad-", "").replace ("-symbolic", "")
        );

        visible = true;
    }
}
