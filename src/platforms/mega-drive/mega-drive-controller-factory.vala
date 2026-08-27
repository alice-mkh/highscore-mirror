// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.MegaDrive.PadController : Highscore.Controller {
    public PadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Control Pad");

        add_sections ("dpad", "face-buttons", "menu", null);

        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Directional Button"),
            Hs.MegaDriveButton.UP,
            Hs.MegaDriveButton.DOWN,
            Hs.MegaDriveButton.LEFT,
            Hs.MegaDriveButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "a", _("Button A"), Hs.MegaDriveButton.A,
            "b", _("Button B"), Hs.MegaDriveButton.B,
            "c", _("Button C"), Hs.MegaDriveButton.C,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "start", _("Start Button"), Hs.MegaDriveButton.START,
            null
        );

        var dpad = get_control ("dpad") as DpadControl;
        dpad.behavior = LOOSE;

        var region = RegionUtils.get_current ();

        if (region == ASIA)
            get_control ("start").color = BLUE;
        else if (region != NORTH_AMERICA && region != BRAZIL)
            get_control ("start").color = RED;
    }

    private void set_pressed (int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->mega_drive.pad_buttons[player], button, pressed);
        });
    }
}

private class Highscore.MegaDrive.SixButtonPadController : Highscore.Controller {
    public SixButtonPadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Control Pad (6-Button)");
        icon_name = "platform-mega-drive-6button-symbolic";

        add_sections ("dpad", "face-buttons", "menu", null);

        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Directional Button"),
            Hs.MegaDriveButton.UP,
            Hs.MegaDriveButton.DOWN,
            Hs.MegaDriveButton.LEFT,
            Hs.MegaDriveButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "a", _("Button A"), Hs.MegaDriveButton.A,
            "b", _("Button B"), Hs.MegaDriveButton.B,
            "c", _("Button C"), Hs.MegaDriveButton.C,
            "x", _("Button X"), Hs.MegaDriveButton.X,
            "y", _("Button Y"), Hs.MegaDriveButton.Y,
            "z", _("Button Z"), Hs.MegaDriveButton.Z,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "mode",  _("Mode Button"),  Hs.MegaDriveButton.MODE,
            "start", _("Start Button"), Hs.MegaDriveButton.START,
            null
        );

        var dpad = get_control ("dpad") as DpadControl;
        dpad.behavior = LOOSE;

        var region = RegionUtils.get_current ();

        if (region == ASIA) {
            get_control ("start").label_id = "start-jp";
            get_control ("start").color = BLUE;
        } else if (region != NORTH_AMERICA && region != BRAZIL) {
            get_control ("start").color = RED;
        }
    }

    private void set_pressed (int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->mega_drive.pad_buttons[player], button, pressed);
        });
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
