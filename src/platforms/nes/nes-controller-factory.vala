// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.Nes.PadController : Highscore.Controller {
    public PadController (Hs.Platform platform, Game? game, string id) {
        Object (platform: platform, game: game, id: id);
    }

    construct {
        var region = RegionUtils.get_current ();
        bool is_famicom = region == ASIA;

        name = is_famicom ? _("Famicom Controller") : _("NES Controller");

        add_sections ("dpad", "face-buttons", "menu", "mic", null);

        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Control Pad"),
            Hs.NesButton.UP,
            Hs.NesButton.DOWN,
            Hs.NesButton.LEFT,
            Hs.NesButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "a", _("A Button"), Hs.NesButton.A,
            "b", _("B Button"), Hs.NesButton.B,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "select", _("Select"), Hs.NesButton.SELECT,
            "start",  _("Start"),  Hs.NesButton.START,
            null
        );

        var toggle_mic_button = new ButtonControl ("toggle-mic", _("Toggle Mic"));
        toggle_mic_button.activate.connect ((runner, player, pressed) => {
            set_toggle_mic_button_pressed (runner, pressed);
        });
        add_control ("mic", toggle_mic_button);

        if (is_famicom) {
            diagram_name = "famicom";
        } else {
            get_control ("a").color = RED;
            get_control ("b").color = RED;
        }
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->nes.pad_buttons[player], button, pressed);
        });
    }

    private static void set_toggle_mic_button_pressed (Runner runner, bool pressed) {
        var delegate = runner.delegate as RunnerDelegate;

        if (pressed)
            delegate.mic_level = LOUD;
        else
            delegate.mic_level = QUIET;
    }
}

private class Highscore.Nes.ZapperController : PadController {
    public ZapperController (Hs.Platform platform, Game? game, string id) {
        Object (platform: platform, game: game, id: id);
    }

    construct {
        name = _("Zapper");
        icon_name = "platform-nes-zapper-symbolic";

        add_section ("zapper");

        var zapper = new PointerControl ("zapper", _("Zapper"));
        zapper.pressed.connect (zapper_fire_cb);
        zapper.moved.connect (zapper_fire_cb);
        zapper.released.connect (zapper_stop_cb);
        add_control ("zapper", zapper);

        set_for_screen (Highscore.ScreenSet.DEFAULT_SCREEN, zapper);

        diagram_name = "nes-zapper";
        touch_overlay_name = "nes";
    }

    private static void zapper_fire_cb (Runner runner, uint player, double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            state->nes.zapper_fire = true;
            state->nes.zapper_x = x;
            state->nes.zapper_y = y;
        });
    }

    private static void zapper_stop_cb (Runner runner, uint player) {
        runner.input_buffer.modify_input_state (state => {
            state->nes.zapper_fire = false;
        });
    }
}

private class Highscore.Nes.PaddleController : Highscore.Controller {
    private const double PADDLE_SPEED = 4;

    public PaddleController (Hs.Platform platform, Game? game, string id) {
        Object (platform: platform, game: game, id: id);
    }

    construct {
        name = _("Arkanoid Controller");
        icon_name = "platform-nes-arkanoid-symbolic";

        add_sections ("paddle", "buttons", "menu", null);

        var paddle = new RotaryControl ("paddle", _("Paddle"));
        paddle.rotated.connect (paddle_rotated_cb);
        add_control ("paddle", paddle);

        var button = new ButtonControl ("button", _("Button"));
        button.activate.connect (paddle_button_cb);
        add_control ("buttons", button);

        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "select", _("Select"), Hs.NesButton.SELECT,
            "start",  _("Start"),  Hs.NesButton.START,
            null
        );
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->nes.pad_buttons[player], button, pressed);
        });
    }

    private static void paddle_rotated_cb (Runner runner, uint player, double delta) {
        runner.input_buffer.modify_input_state (state => {
            state->nes.paddle_speed = delta * PADDLE_SPEED;
            state->nes.paddle_position = double.NAN;
        });
    }

    private static void paddle_button_cb (Runner runner, uint player, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            state->nes.paddle_button = pressed;
        });
    }
}

public class Highscore.Nes.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = NES;
        n_players = Hs.NES_MAX_PLAYERS;

        add_controller_id ("nes");
        add_controller_id ("nes-zapper");
        add_controller_id ("nes-paddle");
    }

    protected override Highscore.Controller? create_controller (string id) {
        if (id == "nes")
            return new PadController (platform, game, id);

        if (id == "nes-zapper")
            return new ZapperController (platform, game, id);

        if (id == "nes-paddle")
            return new PaddleController (platform, game, id);

        return null;
    }
}
