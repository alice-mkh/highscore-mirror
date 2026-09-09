// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.PcEngine.PadController : Highscore.Controller {
    private DpadControl dpad;
    private ButtonControl i;
    private ButtonControl ii;
    private ButtonControl select;
    private ButtonControl run;

    public PadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        var region = RegionUtils.get_current ();
        bool is_tg16 = region != ASIA && region != FRANCE;

        name = is_tg16 ? _("Turbo Pad") : _("PC Engine Pad");

        dpad = new DpadControl ("dpad", _("Direction Key"));
        add_control ("dpad", dpad);

        i  = new ButtonControl ("i",  _("Button Ⅰ"));
        ii = new ButtonControl ("ii", _("Button Ⅱ"));
        add_controls ("face-buttons", i, ii, null);

        select = new ButtonControl ("select", _("Select Button"));
        run    = new ButtonControl ("run",    _("Run Button"));
        add_controls ("menu", select, run, null);

        if (is_tg16)
            diagram_name = "turbografx-16";

        bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("menu"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
            }),
        });
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.PcEngineButton.UP,     dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.PcEngineButton.DOWN,   dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.PcEngineButton.LEFT,   dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.PcEngineButton.RIGHT,  dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.PcEngineButton.I,      i.get_pressed ());
        set_bit (ref buttons, Hs.PcEngineButton.II,     ii.get_pressed ());
        set_bit (ref buttons, Hs.PcEngineButton.SELECT, select.get_pressed ());
        set_bit (ref buttons, Hs.PcEngineButton.RUN,    run.get_pressed ());

        state->pc_engine.pad_buttons[player] = buttons;
    }
}

private class Highscore.PcEngine.SixButtonPadController : Highscore.Controller {
    private DpadControl dpad;
    private ButtonControl i;
    private ButtonControl ii;
    private ButtonControl iii;
    private ButtonControl iv;
    private ButtonControl v;
    private ButtonControl vi;
    private ButtonControl select;
    private ButtonControl run;

    public SixButtonPadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        var region = RegionUtils.get_current ();
        bool is_tg16 = region != ASIA && region != FRANCE;

        name = _("Arcade Pad 6");
        icon_name = "platform-pc-engine-6button-symbolic";

        dpad = new DpadControl ("dpad", _("Direction Key"));
        add_control ("dpad", dpad);

        i   = new ButtonControl ("i",   _("Button Ⅰ"));
        ii  = new ButtonControl ("ii",  _("Button Ⅱ"));
        iii = new ButtonControl ("iii", _("Button Ⅲ"));
        iv  = new ButtonControl ("iv",  _("Button Ⅳ"));
        v   = new ButtonControl ("v",   _("Button Ⅴ"));
        vi  = new ButtonControl ("vi",  _("Button Ⅵ"));
        add_controls ("face-buttons", i, ii, iii, iv, v, vi, null);

        select = new ButtonControl ("select", _("Select Button"));
        run    = new ButtonControl ("run",    _("Run Button"));
        add_controls ("menu", select, run, null);
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.PcEngineButton.UP,     dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.PcEngineButton.DOWN,   dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.PcEngineButton.LEFT,   dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.PcEngineButton.RIGHT,  dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.PcEngineButton.I,      i.get_pressed ());
        set_bit (ref buttons, Hs.PcEngineButton.II,     ii.get_pressed ());
        set_bit (ref buttons, Hs.PcEngineButton.III,    iii.get_pressed ());
        set_bit (ref buttons, Hs.PcEngineButton.IV,     iv.get_pressed ());
        set_bit (ref buttons, Hs.PcEngineButton.V,      v.get_pressed ());
        set_bit (ref buttons, Hs.PcEngineButton.VI,     vi.get_pressed ());
        set_bit (ref buttons, Hs.PcEngineButton.SELECT, select.get_pressed ());
        set_bit (ref buttons, Hs.PcEngineButton.RUN,    run.get_pressed ());

        state->pc_engine.pad_buttons[player] = buttons;
    }
}

public class Highscore.PcEngine.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = PC_ENGINE;
        n_players = Hs.PC_ENGINE_MAX_PLAYERS;

        add_controller_id ("pc-engine");
        add_controller_id ("pc-engine-6button");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "pc-engine")
            return new PadController (platform, game, runner, player, id);

        if (id == "pc-engine-6button")
            return new SixButtonPadController (platform, game, runner, player, id);

        return null;
    }
}
