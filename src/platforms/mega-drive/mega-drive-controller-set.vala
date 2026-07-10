// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaDrive.ControllerSet : PlatformControllerSet {
    public ControllerSet (Game? game) {
        Object (game: game);
    }

    construct {
        platform = MEGA_DRIVE;
        n_players = Hs.MEGA_DRIVE_MAX_PLAYERS;

        var controller = new PlatformController (
            platform, game, "mega-drive", _("Control Pad")
        );
        controller.add_sections ("dpad", "face-buttons", "menu", null);

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "dpad", _("Directional Button"),
            Hs.MegaDriveButton.UP,
            Hs.MegaDriveButton.DOWN,
            Hs.MegaDriveButton.LEFT,
            Hs.MegaDriveButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "face-buttons",
            "a", _("Button A"), Hs.MegaDriveButton.A,
            "b", _("Button B"), Hs.MegaDriveButton.B,
            "c", _("Button C"), Hs.MegaDriveButton.C,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "start", _("Start Button"), Hs.MegaDriveButton.START,
            null
        );

        var dpad = controller.get_control ("dpad") as DpadControl;
        dpad.behavior = LOOSE;

        var region = RegionUtils.get_current ();

        if (region == ASIA)
            controller.get_control ("start").color = BLUE;
        else if (region != NORTH_AMERICA && region != BRAZIL)
            controller.get_control ("start").color = RED;

        add_controller (controller);

        // 6-button controller

        controller = new PlatformController (
            platform, game,
            "mega-drive-6button",
            _("Control Pad (6-Button)"),
            "platform-mega-drive-6button-symbolic"
        );
        controller.add_sections ("dpad", "face-buttons", "menu", null);

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "dpad", _("Directional Button"),
            Hs.MegaDriveButton.UP,
            Hs.MegaDriveButton.DOWN,
            Hs.MegaDriveButton.LEFT,
            Hs.MegaDriveButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "face-buttons",
            "a", _("Button A"), Hs.MegaDriveButton.A,
            "b", _("Button B"), Hs.MegaDriveButton.B,
            "c", _("Button C"), Hs.MegaDriveButton.C,
            "x", _("Button X"), Hs.MegaDriveButton.X,
            "y", _("Button Y"), Hs.MegaDriveButton.Y,
            "z", _("Button Z"), Hs.MegaDriveButton.Z,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "mode",  _("Mode Button"),  Hs.MegaDriveButton.MODE,
            "start", _("Start Button"), Hs.MegaDriveButton.START,
            null
        );

        dpad = controller.get_control ("dpad") as DpadControl;
        dpad.behavior = LOOSE;

        if (region == ASIA) {
            controller.get_control ("start").label_id = "start-jp";
            controller.get_control ("start").color = BLUE;
        } else if (region != NORTH_AMERICA && region != BRAZIL) {
            controller.get_control ("start").color = RED;
        }

        add_controller (controller);

        default_controller = "mega-drive";
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->mega_drive.pad_buttons[player], button, pressed);
        });
    }
}
