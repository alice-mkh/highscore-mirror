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

        if (base_platform == GAME_GEAR) {
            switch (keyval) {
            case Gdk.Key.Up:
                return Hs.GameGearButton.UP;
            case Gdk.Key.Down:
                return Hs.GameGearButton.DOWN;
            case Gdk.Key.Left:
                return Hs.GameGearButton.LEFT;
            case Gdk.Key.Right:
                return Hs.GameGearButton.RIGHT;
            case Gdk.Key.d:
                return Hs.GameGearButton.TWO;
            case Gdk.Key.s:
                return Hs.GameGearButton.ONE;
            case Gdk.Key.Return:
                return Hs.GameGearButton.START;
            }
        }

        if (base_platform == MASTER_SYSTEM) {
            switch (keyval) {
            case Gdk.Key.Up:
                return Hs.MasterSystemButton.UP;
            case Gdk.Key.Down:
                return Hs.MasterSystemButton.DOWN;
            case Gdk.Key.Left:
                return Hs.MasterSystemButton.LEFT;
            case Gdk.Key.Right:
                return Hs.MasterSystemButton.RIGHT;
            case Gdk.Key.d:
                return Hs.MasterSystemButton.TWO;
            case Gdk.Key.s:
                return Hs.MasterSystemButton.ONE;
            case Gdk.Key.Return:
                return Hs.MasterSystemButton.START;
            }
        }

        if (base_platform == SG1000) {
            switch (keyval) {
            case Gdk.Key.Up:
                return Hs.Sg1000Button.UP;
            case Gdk.Key.Down:
                return Hs.Sg1000Button.DOWN;
            case Gdk.Key.Left:
                return Hs.Sg1000Button.LEFT;
            case Gdk.Key.Right:
                return Hs.Sg1000Button.RIGHT;
            case Gdk.Key.d:
                return Hs.Sg1000Button.TWO;
            case Gdk.Key.s:
                return Hs.Sg1000Button.ONE;
            case Gdk.Key.Return:
                return Hs.Sg1000Button.START;
            }
        }

        return -1;
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        if (core == null)
            return;

        double aspect_ratio = core.get_aspect_ratio ();
        var texture = core.get_texture ();

        int widget_width = get_width () * scale_factor;
        int widget_height = get_height () * scale_factor;
        double widget_aspect_ratio = widget_width / (double) widget_height;

        Graphene.Rect rect = {};

        if (widget_aspect_ratio > aspect_ratio) {
            rect.size.width = Math.ceilf (widget_height * (float) aspect_ratio);
            rect.origin.x = Math.floorf ((widget_width - rect.size.width) / 2);
            rect.origin.y = 0;
            rect.size.height = widget_height;
        } else {
            rect.size.height = Math.ceilf (widget_width / (float) aspect_ratio);
            rect.origin.x = 0;
            rect.origin.y = Math.floorf ((widget_height - rect.size.height) / 2);
            rect.size.width = widget_width;
        }

        snapshot.scale (1.0f / scale_factor, 1.0f / scale_factor);

        if (rect.size.width > texture.width || rect.size.height > texture.height) {
            float lower_scale = float.max (1, Math.ceilf (float.min (
                widget_width / texture.width,
                widget_height / texture.height
            )));

            float upper_scale = float.max (1, 1 + Math.ceilf (float.min (
                widget_width / texture.width,
                widget_height / texture.height
            )));

            Graphene.Rect intermediate_rect = {};

            double upscale_amount_x = rect.size.width / (texture.width * lower_scale) - 1;
            double upscale_amount_y = rect.size.height / (texture.height * lower_scale) - 1;
            double downscale_amount_x = 1 - rect.size.width / (texture.width * upper_scale);
            double downscale_amount_y = 1 - rect.size.height / (texture.height * upper_scale);

            intermediate_rect.origin.x = 0;
            intermediate_rect.origin.y = 0;

            if (upscale_amount_x < downscale_amount_x)
                intermediate_rect.size.width = texture.width * lower_scale;
            else
                intermediate_rect.size.width = texture.width * upper_scale;

            if (upscale_amount_y < downscale_amount_y)
                intermediate_rect.size.height = texture.height * lower_scale;
            else
                intermediate_rect.size.height = texture.height * upper_scale;

            snapshot.translate ({ rect.origin.x, rect.origin.y });
            snapshot.scale (
                rect.size.width / intermediate_rect.size.width,
                rect.size.height / intermediate_rect.size.height
            );
            snapshot.append_scaled_texture (texture, NEAREST, intermediate_rect);
        } else {
            snapshot.append_scaled_texture (texture, TRILINEAR, rect);
        }
    }
}
