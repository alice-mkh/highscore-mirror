// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.WonderSwanRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.WonderSwanButton> key_mapping_landscape;
    private HashTable<int, Hs.WonderSwanButton> key_mapping_portrait;
    private HashTable<Gamepad.Button, Hs.WonderSwanButton> button_mapping_landscape;
    private HashTable<Gamepad.Button, Hs.WonderSwanButton> button_mapping_portrait;

    private bool pressed[11];

    private bool portrait;

    private Gtk.Button orientation_button;

    construct {
        key_mapping_landscape = new HashTable<int, Hs.WonderSwanButton> (direct_hash, direct_equal);
        key_mapping_landscape[Linux.Input.KEY_UP]    = X1;
        key_mapping_landscape[Linux.Input.KEY_RIGHT] = X2;
        key_mapping_landscape[Linux.Input.KEY_DOWN]  = X3;
        key_mapping_landscape[Linux.Input.KEY_LEFT]  = X4;
        key_mapping_landscape[Linux.Input.KEY_W]     = Y1;
        key_mapping_landscape[Linux.Input.KEY_D]     = Y2;
        key_mapping_landscape[Linux.Input.KEY_S]     = Y3;
        key_mapping_landscape[Linux.Input.KEY_A]     = Y4;
        key_mapping_landscape[Linux.Input.KEY_Z]     = B;
        key_mapping_landscape[Linux.Input.KEY_X]     = A;
        key_mapping_landscape[Linux.Input.KEY_ENTER] = START;

        key_mapping_portrait = new HashTable<int, Hs.WonderSwanButton> (direct_hash, direct_equal);
        key_mapping_portrait[Linux.Input.KEY_UP]    = Y2;
        key_mapping_portrait[Linux.Input.KEY_RIGHT] = Y3;
        key_mapping_portrait[Linux.Input.KEY_DOWN]  = Y4;
        key_mapping_portrait[Linux.Input.KEY_LEFT]  = Y1;
        key_mapping_portrait[Linux.Input.KEY_W]     = X2;
        key_mapping_portrait[Linux.Input.KEY_D]     = X3;
        key_mapping_portrait[Linux.Input.KEY_S]     = X4;
        key_mapping_portrait[Linux.Input.KEY_A]     = X1;
        key_mapping_portrait[Linux.Input.KEY_Z]     = B;
        key_mapping_portrait[Linux.Input.KEY_X]     = A;
        key_mapping_portrait[Linux.Input.KEY_ENTER] = START;

        button_mapping_landscape = new HashTable<Gamepad.Button, Hs.WonderSwanButton> (direct_hash, direct_equal);
        button_mapping_landscape[Gamepad.Button.UP]    = X1;
        button_mapping_landscape[Gamepad.Button.RIGHT] = X2;
        button_mapping_landscape[Gamepad.Button.DOWN]  = X3;
        button_mapping_landscape[Gamepad.Button.LEFT]  = X4;
        button_mapping_landscape[Gamepad.Button.SOUTH] = B;
        button_mapping_landscape[Gamepad.Button.EAST]  = A;
        button_mapping_landscape[Gamepad.Button.START] = START;

        button_mapping_portrait = new HashTable<Gamepad.Button, Hs.WonderSwanButton> (direct_hash, direct_equal);
        button_mapping_portrait[Gamepad.Button.UP]    = Y2;
        button_mapping_portrait[Gamepad.Button.RIGHT] = Y3;
        button_mapping_portrait[Gamepad.Button.DOWN]  = Y4;
        button_mapping_portrait[Gamepad.Button.LEFT]  = Y1;
        button_mapping_portrait[Gamepad.Button.SOUTH] = B;
        button_mapping_portrait[Gamepad.Button.EAST]  = A;
        button_mapping_portrait[Gamepad.Button.START] = START;

        orientation_button = new Gtk.Button () {
            icon_name = "wonderswan-portrait-symbolic",
        };

        orientation_button.add_css_class ("orientation");

        orientation_button.clicked.connect (() => {
            portrait = !portrait;

            update_rotation (true);
        });

        update_rotation (false);
    }

    private void update_rotation (bool animate) {
        if (portrait) {
            runner.rotate (270_DEG, animate);
            orientation_button.add_css_class ("rotated");
            orientation_button.tooltip_text = _("Rotate to Landscape");
        } else {
            runner.rotate (0_DEG, animate);
            orientation_button.remove_css_class ("rotated");
            orientation_button.tooltip_text = _("Rotate to Portrait");
        }

        release_all_buttons ();
    }

    public override void save_state (KeyFile metadata) throws Error {
        metadata.set_boolean ("WonderSwan", "Portrait", portrait);
    }

    public override void load_state (KeyFile metadata) throws Error {
        try {
            portrait = metadata.get_boolean ("WonderSwan", "Portrait");
        } catch (KeyFileError e) {
            portrait = false;
        }

        update_rotation (false);
    }

    private inline HashTable<int, Hs.WonderSwanButton> get_current_key_mapping () {
        if (portrait)
            return key_mapping_portrait;
        else
            return key_mapping_landscape;
    }

    private inline HashTable<Gamepad.Button, Hs.WonderSwanButton> get_current_button_mapping () {
        if (portrait)
            return button_mapping_portrait;
        else
            return button_mapping_landscape;
    }

    public override bool key_pressed (int keycode) {
        var ws_core = runner.core as Hs.WonderSwanCore;

        var key_mapping = get_current_key_mapping ();

        if (keycode in key_mapping) {
            var btn = key_mapping[keycode];

            if (!pressed[btn]) {
                ws_core.button_pressed (btn);
                pressed[btn] = true;
            }

            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        var ws_core = runner.core as Hs.WonderSwanCore;

        var key_mapping = get_current_key_mapping ();

        if (keycode in key_mapping) {
            var btn = key_mapping[keycode];
            if (pressed[btn]) {
                ws_core.button_released (btn);
                pressed[btn] = false;
            }
        }
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        var ws_core = runner.core as Hs.WonderSwanCore;

        var button_mapping = get_current_button_mapping ();

        if (!(button in button_mapping))
            return;

        var btn = button_mapping[button];

        if (!portrait && (btn == X1 || btn == X2 || btn == X3 || btn == X4)) {
            update_x_state (gamepad);
            return;
        }

        if (portrait && (btn == Y1 || btn == Y2 || btn == Y3 || btn == Y4)) {
            update_y_state (gamepad);
            return;
        }

        if (!pressed[btn]) {
            ws_core.button_pressed (btn);
            pressed[btn] = true;
        }
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        var ws_core = runner.core as Hs.WonderSwanCore;

        var button_mapping = get_current_button_mapping ();

        if (!(button in button_mapping))
            return;

        var btn = button_mapping[button];

        if (!portrait && (btn == X1 || btn == X2 || btn == X3 || btn == X4)) {
            update_x_state (gamepad);
            return;
        }

        if (portrait && (btn == Y1 || btn == Y2 || btn == Y3 || btn == Y4)) {
            update_y_state (gamepad);
            return;
        }

        if (pressed[btn]) {
            ws_core.button_released (btn);
            pressed[btn] = false;
        }
    }

    public override void gamepad_analog_moved (Gamepad gamepad, Gamepad.Analog analog, double x, double y) {
        if (analog == LEFT) {
            if (portrait)
                update_y_state (gamepad);
            else
                update_x_state (gamepad);
            return;
        }

        if (analog == RIGHT) {
            if (portrait)
                update_x_state (gamepad);
            else
                update_y_state (gamepad);
            return;
        }
    }

    private void update_x_state (Gamepad gamepad) {
        var ws_core = runner.core as Hs.WonderSwanCore;

        double x = gamepad.get_analog_x (LEFT);
        double y = gamepad.get_analog_y (LEFT);

        bool up_pressed = false;
        bool down_pressed = false;
        bool left_pressed = false;
        bool right_pressed = false;

        if (!portrait) {
            up_pressed = gamepad.get_button_pressed (UP);
            down_pressed = gamepad.get_button_pressed (DOWN);
            left_pressed = gamepad.get_button_pressed (LEFT);
            right_pressed = gamepad.get_button_pressed (RIGHT);
        }

        if (Math.sqrt (x * x + y * y) > 0.5) {
            double angle = Math.atan2 (y, x);
            up_pressed    |= (angle >= -Math.PI * 5 / 6) && (angle < -Math.PI     / 6);
            down_pressed  |= (angle >=  Math.PI     / 6) && (angle <  Math.PI * 5 / 6);
            left_pressed  |= (angle >=  Math.PI * 2 / 3) || (angle < -Math.PI * 2 / 3);
            right_pressed |= (angle >= -Math.PI     / 3) && (angle <  Math.PI     / 3);
        }

        Hs.WonderSwanButton up_button, down_button, left_button, right_button;

        if (portrait) {
            left_button  = X1;
            up_button    = X2;
            right_button = X3;
            down_button  = X4;
        } else {
            up_button    = X1;
            right_button = X2;
            down_button  = X3;
            left_button  = X4;
        }

        if (up_pressed != pressed[up_button]) {
            pressed[up_button] = up_pressed;

            if (up_pressed)
                ws_core.button_pressed (up_button);
            else
                ws_core.button_released (up_button);
        }

        if (down_pressed != pressed[down_button]) {
            pressed[down_button] = down_pressed;

            if (down_pressed)
                ws_core.button_pressed (down_button);
            else
                ws_core.button_released (down_button);
        }

        if (left_pressed != pressed[left_button]) {
            pressed[left_button] = left_pressed;

            if (left_pressed)
                ws_core.button_pressed (left_button);
            else
                ws_core.button_released (left_button);
        }

        if (right_pressed != pressed[right_button]) {
            pressed[right_button] = right_pressed;

            if (right_pressed)
                ws_core.button_pressed (right_button);
            else
                ws_core.button_released (right_button);
        }
    }

    private void update_y_state (Gamepad gamepad) {
        var ws_core = runner.core as Hs.WonderSwanCore;

        double x = gamepad.get_analog_x (RIGHT);
        double y = gamepad.get_analog_y (RIGHT);

        bool up_pressed = false;
        bool down_pressed = false;
        bool left_pressed = false;
        bool right_pressed = false;

        if (portrait) {
            up_pressed = gamepad.get_button_pressed (UP);
            down_pressed = gamepad.get_button_pressed (DOWN);
            left_pressed = gamepad.get_button_pressed (LEFT);
            right_pressed = gamepad.get_button_pressed (RIGHT);
        }

        if (Math.sqrt (x * x + y * y) > 0.5) {
            double angle = Math.atan2 (y, x);
            up_pressed    |= (angle >= -Math.PI * 5 / 6) && (angle < -Math.PI     / 6);
            down_pressed  |= (angle >=  Math.PI     / 6) && (angle <  Math.PI * 5 / 6);
            left_pressed  |= (angle >=  Math.PI * 2 / 3) || (angle < -Math.PI * 2 / 3);
            right_pressed |= (angle >= -Math.PI     / 3) && (angle <  Math.PI     / 3);
        }

        Hs.WonderSwanButton up_button, down_button, left_button, right_button;

        if (portrait) {
            left_button  = Y1;
            up_button    = Y2;
            right_button = Y3;
            down_button  = Y4;
        } else {
            up_button    = Y1;
            right_button = Y2;
            down_button  = Y3;
            left_button  = Y4;
        }

        if (up_pressed != pressed[up_button]) {
            pressed[up_button] = up_pressed;

            if (up_pressed)
                ws_core.button_pressed (up_button);
            else
                ws_core.button_released (up_button);
        }

        if (down_pressed != pressed[down_button]) {
            pressed[down_button] = down_pressed;

            if (down_pressed)
                ws_core.button_pressed (down_button);
            else
                ws_core.button_released (down_button);
        }

        if (left_pressed != pressed[left_button]) {
            pressed[left_button] = left_pressed;

            if (left_pressed)
                ws_core.button_pressed (left_button);
            else
                ws_core.button_released (left_button);
        }

        if (right_pressed != pressed[right_button]) {
            pressed[right_button] = right_pressed;

            if (right_pressed)
                ws_core.button_pressed (right_button);
            else
                ws_core.button_released (right_button);
        }
    }

    private void release_all_buttons () {
        var ws_core = runner.core as Hs.WonderSwanCore;

        for (int btn = 0; btn <= Hs.WonderSwanButton.START; btn++) {
            if (pressed[btn]) {
                ws_core.button_released (btn);
                pressed[btn] = false;
            }
        }
    }

    public override Gtk.Widget? get_header_widget () {
        return orientation_button;
    }
}
