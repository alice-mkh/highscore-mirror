// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.CoreView : Gtk.Widget {
    private weak Core _core;
    public weak Core core {
        get { return _core; }
        set {
            _core = value;

            if (core != null)
                core.redraw.connect (queue_draw);
        }
    }

    public CoreView () {
        focusable = true;

        var controller = new Gtk.EventControllerKey ();
        controller.key_pressed.connect ((keyval, keycode, state) => {
            if (core == null)
                return Gdk.EVENT_PROPAGATE;

            keyval = Gdk.keyval_to_lower (keyval);

            int button = map_button (keyval);

            if (button >= 0) {
                core.button_pressed (1, button);
                return Gdk.EVENT_STOP;
            }

            return Gdk.EVENT_PROPAGATE;
        });
        controller.key_released.connect ((keyval, keycode, state) => {
            if (core == null)
                return;

            keyval = Gdk.keyval_to_lower (keyval);

            int button = map_button (keyval);

            if (button >= 0)
                core.button_released (1, button);
        });
        add_controller (controller);
    }

    static construct {
        set_css_name ("core-view");
    }

    private int map_button (uint keyval) {
        var base_platform = core.platform.get_base_platform ();

        if (base_platform == GAME_BOY) {
            switch (keyval) {
            case Gdk.Key.Up:
                return Hs.GameBoyButton.UP;
            case Gdk.Key.Down:
                return Hs.GameBoyButton.DOWN;
            case Gdk.Key.Left:
                return Hs.GameBoyButton.LEFT;
            case Gdk.Key.Right:
                return Hs.GameBoyButton.RIGHT;
            case Gdk.Key.d:
                return Hs.GameBoyButton.A;
            case Gdk.Key.s:
                return Hs.GameBoyButton.B;
            case Gdk.Key.Return:
                return Hs.GameBoyButton.START;
            case Gdk.Key.BackSpace:
                return Hs.GameBoyButton.SELECT;
            }
        }

        if (base_platform == GAME_BOY_ADVANCE) {
            switch (keyval) {
            case Gdk.Key.Up:
                return Hs.GameBoyAdvanceButton.UP;
            case Gdk.Key.Down:
                return Hs.GameBoyAdvanceButton.DOWN;
            case Gdk.Key.Left:
                return Hs.GameBoyAdvanceButton.LEFT;
            case Gdk.Key.Right:
                return Hs.GameBoyAdvanceButton.RIGHT;
            case Gdk.Key.d:
                return Hs.GameBoyAdvanceButton.A;
            case Gdk.Key.s:
                return Hs.GameBoyAdvanceButton.B;
            case Gdk.Key.q:
                return Hs.GameBoyAdvanceButton.L;
            case Gdk.Key.e:
                return Hs.GameBoyAdvanceButton.R;
            case Gdk.Key.Return:
                return Hs.GameBoyAdvanceButton.START;
            case Gdk.Key.BackSpace:
                return Hs.GameBoyAdvanceButton.SELECT;
            }
        }

        if (base_platform == NES) {
            switch (keyval) {
            case Gdk.Key.Up:
                return Hs.NesButton.UP;
            case Gdk.Key.Down:
                return Hs.NesButton.DOWN;
            case Gdk.Key.Left:
                return Hs.NesButton.LEFT;
            case Gdk.Key.Right:
                return Hs.NesButton.RIGHT;
            case Gdk.Key.d:
                return Hs.NesButton.A;
            case Gdk.Key.s:
                return Hs.NesButton.B;
            case Gdk.Key.Return:
                return Hs.NesButton.START;
            case Gdk.Key.BackSpace:
                return Hs.NesButton.SELECT;
            }
        }

        return -1;
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        if (core == null)
            return;

        double aspect_ratio = core.get_aspect_ratio ();
        var texture = core.get_texture ();

        int widget_width = get_width ();
        int widget_height = get_height ();
        double widget_aspect_ratio = widget_width / (double) widget_height;

        Graphene.Rect rect = {};

        if (widget_aspect_ratio > aspect_ratio) {
            rect.size.width = widget_height * (float) aspect_ratio;
            rect.origin.x = (widget_width - rect.size.width) / 2;
            rect.origin.y = 0;
            rect.size.height = widget_height;
        } else {
            rect.size.height = widget_width / (float) aspect_ratio;
            rect.origin.x = 0;
            rect.origin.y = (widget_height - rect.size.height) / 2;
            rect.size.width = widget_width;
        }

        snapshot.append_scaled_texture (texture, NEAREST, rect);
    }

    public void save_screenshot () {

    }
}
