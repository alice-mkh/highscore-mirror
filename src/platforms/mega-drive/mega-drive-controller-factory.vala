// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.MegaDrive.PadController : Highscore.Controller {
    private DpadControl dpad;
    private ButtonControl a;
    private ButtonControl b;
    private ButtonControl c;
    private ButtonControl start;

    public PadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Control Pad");

        dpad = new DpadControl ("dpad", _("Directional Button"));
        dpad.behavior = LOOSE;
        add_control ("dpad", dpad);

        a = new ButtonControl ("a", _("Button A"));
        b = new ButtonControl ("b", _("Button B"));
        c = new ButtonControl ("c", _("Button C"));
        add_controls ("face-buttons", a, b, c, null);

        start  = new ButtonControl ("start", _("Start Button"));
        add_control ("menu", start);

        var region = RegionUtils.get_current ();

        if (region == ASIA)
            start.color = BLUE;
        else if (region != NORTH_AMERICA && region != BRAZIL)
            start.color = RED;

        top_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("menu"),
            }),
        });

        bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
            }),
        });
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.MegaDriveButton.UP,    dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.MegaDriveButton.DOWN,  dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.MegaDriveButton.LEFT,  dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.MegaDriveButton.RIGHT, dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.MegaDriveButton.A,     a.get_pressed ());
        set_bit (ref buttons, Hs.MegaDriveButton.B,     b.get_pressed ());
        set_bit (ref buttons, Hs.MegaDriveButton.C,     c.get_pressed ());
        set_bit (ref buttons, Hs.MegaDriveButton.START, start.get_pressed ());

        state->mega_drive.pad_buttons[player] = buttons;
    }
}

private class Highscore.MegaDrive.SixButtonPadController : Highscore.Controller {
    private DpadControl dpad;
    private ButtonControl a;
    private ButtonControl b;
    private ButtonControl c;
    private ButtonControl x;
    private ButtonControl y;
    private ButtonControl z;
    private ButtonControl start;
    private ButtonControl mode;

    public SixButtonPadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Control Pad (6-Button)");
        icon_name = "platform-mega-drive-6button-symbolic";

        dpad = new DpadControl ("dpad", _("Directional Button"));
        dpad.behavior = LOOSE;
        add_control ("dpad", dpad);

        a = new ButtonControl ("a", _("Button A"));
        b = new ButtonControl ("b", _("Button B"));
        c = new ButtonControl ("c", _("Button C"));
        x = new ButtonControl ("x", _("Button X"));
        y = new ButtonControl ("y", _("Button Y"));
        z = new ButtonControl ("z", _("Button Z"));
        add_controls ("face-buttons", a, b, c, x, y, z, null);

        start = new ButtonControl ("start", _("Start Button"));
        add_controls ("start", start);

        mode = new ButtonControl ("mode", _("Mode Button"));
        add_control ("mode", mode);

        var region = RegionUtils.get_current ();

        if (region == ASIA)
            start.color = BLUE;
        else if (region != NORTH_AMERICA && region != BRAZIL)
            start.color = RED;

        if (region == ASIA)
            start.label_id = "start-jp";

        top_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("mode"),
            }),
        });

        bottom_layout = new ControllerLayout ({
            new ControllerLayout.Line ({
                new ControllerLayout.Section ("dpad"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("start"),
                new ControllerLayout.Spacing (),
                new ControllerLayout.Section ("face-buttons"),
            }),
        });
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.MegaDriveButton.UP,    dpad.get_pressed (UP));
        set_bit (ref buttons, Hs.MegaDriveButton.DOWN,  dpad.get_pressed (DOWN));
        set_bit (ref buttons, Hs.MegaDriveButton.LEFT,  dpad.get_pressed (LEFT));
        set_bit (ref buttons, Hs.MegaDriveButton.RIGHT, dpad.get_pressed (RIGHT));
        set_bit (ref buttons, Hs.MegaDriveButton.A,     a.get_pressed ());
        set_bit (ref buttons, Hs.MegaDriveButton.B,     b.get_pressed ());
        set_bit (ref buttons, Hs.MegaDriveButton.C,     c.get_pressed ());
        set_bit (ref buttons, Hs.MegaDriveButton.X,     x.get_pressed ());
        set_bit (ref buttons, Hs.MegaDriveButton.Y,     y.get_pressed ());
        set_bit (ref buttons, Hs.MegaDriveButton.Z,     z.get_pressed ());
        set_bit (ref buttons, Hs.MegaDriveButton.START, start.get_pressed ());
        set_bit (ref buttons, Hs.MegaDriveButton.MODE,  mode.get_pressed ());

        state->mega_drive.pad_buttons[player] = buttons;
    }
}

public class Highscore.MegaDrive.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = MEGA_DRIVE;
        n_players = Hs.MEGA_DRIVE_MAX_PLAYERS;

        add_controller_id ("mega-drive");
        add_controller_id ("mega-drive-6button");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "mega-drive")
            return new PadController (platform, game, runner, player, id);

        if (id == "mega-drive-6button")
            return new SixButtonPadController (platform, game, runner, player, id);

        return null;
    }
}
