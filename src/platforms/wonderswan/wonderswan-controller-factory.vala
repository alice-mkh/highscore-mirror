// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.WonderSwan.Controller : Highscore.Controller {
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

        add_sections ("x", "y", "ab", "menu", "shortcuts", null);

        get_section ("x").title = _("X Buttons");
        get_section ("y").title = _("Y Buttons");

        ControlHelpers.add_buttons_full (
            this, set_pressed, "x",
            "x1", _("X1 Button"), _("X1"), Hs.WonderSwanButton.X1,
            "x2", _("X2 Button"), _("X2"), Hs.WonderSwanButton.X2,
            "x3", _("X3 Button"), _("X3"), Hs.WonderSwanButton.X3,
            "x4", _("X4 Button"), _("X4"), Hs.WonderSwanButton.X4,
            null
        );
        ControlHelpers.add_buttons_full (
            this, set_pressed, "y",
            "y1", _("Y1 Button"), _("Y1"), Hs.WonderSwanButton.Y1,
            "y2", _("Y2 Button"), _("Y2"), Hs.WonderSwanButton.Y2,
            "y3", _("Y3 Button"), _("Y3"), Hs.WonderSwanButton.Y3,
            "y4", _("Y4 Button"), _("Y4"), Hs.WonderSwanButton.Y4,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "ab",
            "a", _("A Button"), Hs.WonderSwanButton.A,
            "b", _("B Button"), Hs.WonderSwanButton.B,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "start", _("Start Button"), Hs.WonderSwanButton.START,
            null
        );

        var shortcut = new ButtonControl (
            "rotate",
            portrait ? _("Rotate to Landscape") : _("Rotate to Portrait")
        );
        shortcut.activate.connect (rotate_cb);
        add_control ("shortcuts", shortcut);
    }

    private void set_pressed (int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->wonderswan.buttons, button, pressed);
        });
    }

    private void rotate_cb (bool pressed) {
        if (runner.paused || !pressed)
            return;

        var delegate = runner.delegate as RunnerDelegate;
        delegate.rotate ();
    }
}

public class Highscore.WonderSwan.ControllerFactory : Highscore.ControllerFactory {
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
