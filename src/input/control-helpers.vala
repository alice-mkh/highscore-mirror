// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.ControlHelpers {
    public delegate void ButtonPressedFunc (Runner runner, uint player, int button, bool pressed);
    public delegate void StickMovedFunc (Runner runner, uint player, double x, double y);

    public void add_button (
        PlatformController controller,
        ButtonPressedFunc callback,
        string id,
        string name,
        string? short_name,
        int button,
        string? section = null
    ) {
        var control = new ButtonControl (id, name, short_name);
        control.activate.connect ((runner, player, pressed) => callback (runner, player, button, pressed));
        controller.add_control (section ?? id, control);
    }

    public void add_buttons (
        PlatformController controller,
        ButtonPressedFunc callback,
        string section,
        ...
    ) {
        var l = va_list ();

        while (true) {
            string? id = l.arg ();
            if (id == null)
                break;

            string name = l.arg ();
            int button = l.arg ();

            add_button (controller, callback, id, name, null, button, section);
        }
    }

    public void add_buttons_full (
        PlatformController controller,
        ButtonPressedFunc callback,
        string section,
        ...
    ) {
        var l = va_list ();

        while (true) {
            string? id = l.arg ();
            if (id == null)
                break;

            string name = l.arg ();
            string? short_name = l.arg ();
            int button = l.arg ();

            add_button (controller, callback, id, name, short_name, button, section);
        }
    }

    public void add_dpad (
        PlatformController controller,
        ButtonPressedFunc callback,
        string id,
        string name,
        int up_button,
        int down_button,
        int left_button,
        int right_button
    ) {
        var control = new DpadControl (id, name);
        control.activate.connect ((runner, player, direction, pressed) => {
            switch (direction) {
                case UP:
                    callback (runner, player, up_button, pressed);
                    break;
                case DOWN:
                    callback (runner, player, down_button, pressed);
                    break;
                case LEFT:
                    callback (runner, player, left_button, pressed);
                    break;
                case RIGHT:
                    callback (runner, player, right_button, pressed);
                    break;
                default:
                    assert_not_reached ();
            }
        });
        controller.add_control (id, control);
    }

    public void add_stick (
        PlatformController controller,
        StickMovedFunc callback,
        string id,
        string name,
        string? section = null
    ) {
        var stick = new StickControl (id, name);
        stick.moved.connect ((runner, player, x, y) => {
            callback (runner, player, x, y);
        });
        controller.add_control (section ?? id, stick);
    }

    public void add_stick_with_button (
        PlatformController controller,
        StickMovedFunc stick_callback,
        ButtonPressedFunc button_callback,
        string stick_id,
        string stick_name,
        string button_id,
        string button_name,
        int button
    ) {
        add_stick (
            controller, stick_callback, stick_id, stick_name
        );
        add_button (
            controller, button_callback,
            button_id, button_name, null, button, stick_id
        );

        var btn = controller.get_control (button_id) as ButtonControl;
        var stick = controller.get_control (stick_id) as StickControl;

        btn.associated_stick = stick;
        stick.associated_button = btn;
    }
}
