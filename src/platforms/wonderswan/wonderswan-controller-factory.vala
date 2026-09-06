// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.WonderSwan.Controller : Highscore.Controller {
    private ButtonControl x[4];
    private ButtonControl y[4];
    private ButtonControl a;
    private ButtonControl b;
    private ButtonControl start;

    public bool portrait { get; construct; }

    public Controller (Hs.Platform platform, Game? game, Runner? runner, uint player, string id, bool portrait) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id, portrait: portrait);
    }

    construct {
        if (portrait)
            name = _("WonderSwan (Portrait)");
        else
            name = _("WonderSwan (Landscape)");

        if (portrait)
            icon_name = "platform-wonderswan-portrait-symbolic";

        x[0] = new ButtonControl ("x1", _("X1 Button"), _("X1"));
        x[1] = new ButtonControl ("x2", _("X2 Button"), _("X2"));
        x[2] = new ButtonControl ("x3", _("X3 Button"), _("X3"));
        x[3] = new ButtonControl ("x4", _("X4 Button"), _("X4"));
        add_controls ("x", x[0], x[1], x[2], x[3], null);
        get_section ("x").title = _("X Buttons");

        y[0] = new ButtonControl ("y1", _("Y1 Button"), _("Y1"));
        y[1] = new ButtonControl ("y2", _("Y2 Button"), _("Y2"));
        y[2] = new ButtonControl ("y3", _("Y3 Button"), _("Y3"));
        y[3] = new ButtonControl ("y4", _("Y4 Button"), _("Y4"));
        add_controls ("y", y[0], y[1], y[2], y[3], null);
        get_section ("y").title = _("Y Buttons");

        a = new ButtonControl ("a", _("A Button"));
        b = new ButtonControl ("b", _("B Button"));
        add_controls ("ab", a, b, null);

        start = new ButtonControl ("start", _("Start Button"));
        add_control ("start", start);

        var shortcut = new ButtonControl (
            "rotate",
            portrait ? _("Rotate to Landscape") : _("Rotate to Portrait")
        );
        shortcut.activate.connect (rotate_cb);
        add_control ("shortcuts", shortcut);
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.WonderSwanButton.X1,    x[0].get_pressed ());
        set_bit (ref buttons, Hs.WonderSwanButton.X2,    x[1].get_pressed ());
        set_bit (ref buttons, Hs.WonderSwanButton.X3,    x[2].get_pressed ());
        set_bit (ref buttons, Hs.WonderSwanButton.X4,    x[3].get_pressed ());
        set_bit (ref buttons, Hs.WonderSwanButton.Y1,    y[0].get_pressed ());
        set_bit (ref buttons, Hs.WonderSwanButton.Y2,    y[1].get_pressed ());
        set_bit (ref buttons, Hs.WonderSwanButton.Y3,    y[2].get_pressed ());
        set_bit (ref buttons, Hs.WonderSwanButton.Y4,    y[3].get_pressed ());
        set_bit (ref buttons, Hs.WonderSwanButton.A,     a.get_pressed ());
        set_bit (ref buttons, Hs.WonderSwanButton.B,     b.get_pressed ());
        set_bit (ref buttons, Hs.WonderSwanButton.START, start.get_pressed ());

        state->wonderswan.buttons = buttons;
    }

    private void rotate_cb (bool pressed) {
        if (runner == null || runner.paused || !pressed)
            return;

        var delegate = runner.delegate as RunnerDelegate;
        delegate.rotate ();
    }
}

internal class Highscore.WonderSwan.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = WONDERSWAN;

        add_controller_id ("wonderswan-landscape");
        add_controller_id ("wonderswan-portrait");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "wonderswan-landscape")
            return new Controller (platform, game, runner, player, id, false);

        if (id == "wonderswan-portrait")
            return new Controller (platform, game, runner, player, id, true);

        return null;
    }
}
