// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/display/placeholder-page.ui")]
public class Highscore.PlaceholderPage : Adw.Bin {
    public ScreenSet? screen_set { get; set; }
    public bool compact { get; set; }

    private BindingGroup screen_set_bindings;

    [GtkChild]
    private unowned Adw.StatusPage page;
    [GtkChild]
    private unowned Gtk.Button button;
    [GtkChild]
    private unowned GamepadHintBar gamepad_hint_bar;
    [GtkChild]
    private unowned KeyboardHintBar keyboard_hint_bar;

    private GamepadController controller;

    construct {
        controller = new GamepadController (this);
        controller.select.connect (activated);

        gamepad_hint_bar.controller = controller;

        controller.bind_property (
            "select-label", keyboard_hint_bar, "select-label", SYNC_CREATE
        );

        screen_set_bindings = new BindingGroup ();

        screen_set_bindings.bind_property (
            "placeholder-icon-name", page, "icon-name", SYNC_CREATE
        );

        screen_set_bindings.bind_property (
            "placeholder-title", page, "title", SYNC_CREATE
        );

        screen_set_bindings.bind_property (
            "placeholder-description", page, "description", SYNC_CREATE
        );

        screen_set_bindings.bind_property (
            "placeholder-description", page, "description", SYNC_CREATE
        );

        screen_set_bindings.bind_property (
            "placeholder-button-label", button, "label", SYNC_CREATE
        );

        screen_set_bindings.bind_property (
            "placeholder-button-label", button, "visible", SYNC_CREATE, string_is_not_empty
        );

        screen_set_bindings.bind_property (
            "placeholder-button-label", controller, "select-label", SYNC_CREATE
        );

        bind_property ("screen-set", screen_set_bindings, "source", DEFAULT);

        notify["compact"].connect (() => {
            if (compact)
                add_css_class ("compact");
            else
                remove_css_class ("compact");
        });
    }

    [GtkCallback]
    private void activated () {
        if (screen_set == null)
            return;

        var runner = screen_set.runner;

        if (runner == null)
            return;

        runner.placeholder_activated ();
    }

    private static bool string_is_not_empty (Binding binding, Value from_value, ref Value to_value) {
        var str = from_value.get_string ();
        to_value = (str != "");
        return true;
    }

    protected override bool grab_focus () {
        return button.grab_focus ();
    }
}
