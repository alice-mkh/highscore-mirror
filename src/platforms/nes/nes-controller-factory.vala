// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.Nes.PadController : Highscore.Controller {
    private DpadControl dpad;
    private ButtonControl a;
    private ButtonControl b;
    private ButtonControl select;
    private ButtonControl start;

    public PadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        var region = RegionUtils.get_current ();
        bool is_famicom = region == ASIA;

        name = is_famicom ? _("Famicom Controller") : _("NES Controller");

        dpad = new DpadControl ("dpad", _("Control Pad"));
        add_control ("dpad", dpad);

        a = new ButtonControl ("a", _("A Button"));
        b = new ButtonControl ("b", _("B Button"));
        add_controls ("face-buttons", a, b, null);

        select = new ButtonControl ("select", _("Select"));
        start  = new ButtonControl ("start",  _("Start"));
        add_controls ("menu", select, start, null);

        var toggle_mic_button = new ButtonControl ("toggle-mic", _("Toggle Mic"));
        toggle_mic_button.activate.connect (set_toggle_mic_button_pressed);
        add_control ("mic", toggle_mic_button);

        if (is_famicom) {
            diagram_name = "famicom";
        } else {
            a.color = RED;
            b.color = RED;
        }

        top_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("mic"),
            }),
        });

        bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("menu"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
            }),
        });

        narrow_bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
            }),
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("menu"),
            }),
        });
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.NesButton.UP,     dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.NesButton.DOWN,   dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.NesButton.LEFT,   dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.NesButton.RIGHT,  dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.NesButton.A,      a.get_pressed ());
        set_bit (ref buttons, Hs.NesButton.B,      b.get_pressed ());
        set_bit (ref buttons, Hs.NesButton.SELECT, select.get_pressed ());
        set_bit (ref buttons, Hs.NesButton.START,  start.get_pressed ());

        state->nes.pad_buttons[player] = buttons;
    }

    private void set_toggle_mic_button_pressed (bool pressed) {
        if (runner == null || player != 1)
            return;

        var delegate = runner.delegate as RunnerDelegate;

        if (pressed)
            delegate.mic_level = LOUD;
        else
            delegate.mic_level = QUIET;
    }
}

private class Highscore.Nes.ZapperController : PadController {
    private PointerControl zapper;

    public ZapperController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Zapper");
        icon_name = "platform-nes-zapper-symbolic";

        zapper = new PointerControl ("zapper", _("Zapper"));
        add_control ("zapper", zapper);
        set_for_screen (Highscore.ScreenSet.DEFAULT_SCREEN, zapper);

        diagram_name = "nes-zapper";
        touch_overlay_name = "nes";
    }

    protected override void write_state (Hs.InputState* state) {
        base.write_state (state);

        state->nes.zapper_fire = zapper.get_pressed ();

        if (state->nes.zapper_fire) {
            state->nes.zapper_x = zapper.get_x ();
            state->nes.zapper_y = zapper.get_y ();
        }
    }
}

private class Highscore.Nes.PaddleController : Highscore.Controller {
    private const double PADDLE_SPEED = 4;

    private RotaryControl paddle;
    private ButtonControl button;
    private ButtonControl select;
    private ButtonControl start;

    public PaddleController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Arkanoid Controller");
        icon_name = "platform-nes-arkanoid-symbolic";

        paddle = new RotaryControl ("paddle", _("Paddle"));
        add_control ("paddle", paddle);

        button = new ButtonControl ("button", _("Button"));
        add_control ("button", button);

        select = new ButtonControl ("select", _("Select"));
        start  = new ButtonControl ("start",  _("Start"));
        add_controls ("menu", select, start, null);
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.NesButton.SELECT, select.get_pressed ());
        set_bit (ref buttons, Hs.NesButton.START,  start.get_pressed ());

        state->nes.pad_buttons[player] = buttons;

        state->nes.paddle_speed = paddle.get_delta () * PADDLE_SPEED;
        state->nes.paddle_position = double.NAN;
        state->nes.paddle_button = button.get_pressed ();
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

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "nes")
            return new PadController (platform, game, runner, player, id);

        if (id == "nes-zapper")
            return new ZapperController (platform, game, runner, player, id);

        if (id == "nes-paddle")
            return new PaddleController (platform, game, runner, player, id);

        return null;
    }
}
